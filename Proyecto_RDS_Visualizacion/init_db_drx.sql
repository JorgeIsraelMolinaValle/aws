"""
Módulo: lambda_etl.py
Descripción: Función AWS Lambda para el procesamiento automático y limpieza de datos estructurados.
Arquitectura: Serverless (Event-driven).
"""

import io
import os
import urllib.parse
import logging
import boto3
import pandas as pd

# Configuración de logging para AWS CloudWatch
logger = logging.getLogger()
logger.setLevel(logging.INFO)

# Inicialización del cliente fuera del handler para reutilizar conexiones (Warm Start)
s3_client = boto3.client('s3')

# Configuración de rutas (idealmente variables de entorno en Lambda)
PREFIX_ORIGEN = os.environ.get('PREFIX_ORIGEN', 'datos-crudos/')
PREFIX_DESTINO = os.environ.get('PREFIX_DESTINO', 'datos-procesados/')

def aplicar_transformaciones(df: pd.DataFrame) -> pd.DataFrame:
    """
    Aplica las reglas de negocio (ETL) al DataFrame.
    Separado del handler para permitir pruebas unitarias locales.
    """
    logger.info(f"Iniciando limpieza. Filas originales: {len(df)}")
    
    # 1. Eliminación de registros con datos faltantes
    df = df.dropna()
    
    # 2. Redondeo numérico
    cols_numericas = df.select_dtypes(include=['float64', 'int64']).columns
    df[cols_numericas] = df[cols_numericas].round(4)
    
    # 3. Eliminación de duplicados
    df = df.drop_duplicates()
    
    logger.info(f"Limpieza finalizada. Filas resultantes: {len(df)}")
    return df

def lambda_handler(event, context):
    """Punto de entrada principal para el evento de S3."""
    try:
        # Extracción segura de metadatos del evento
        record = event['Records'][0]['s3']
        bucket = record['bucket']['name']
        key = urllib.parse.unquote_plus(record['object']['key'], encoding='utf-8')
        
        logger.info(f"Evento detectado en bucket: {bucket}, archivo: {key}")

        # Validación de seguridad y prevención de loops infinitos
        if not key.startswith(PREFIX_ORIGEN):
            logger.warning(f"Archivo ignorado. {key} no pertenece al prefijo {PREFIX_ORIGEN}")
            return {'status': 'skipped', 'reason': 'Invalid prefix'}

        # ==========================================
        # FASE 1: EXTRACCIÓN (Extract)
        # ==========================================
        respuesta = s3_client.get_object(Bucket=bucket, Key=key)
        df_crudo = pd.read_csv(respuesta['Body'])
        
        # ==========================================
        # FASE 2: TRANSFORMACIÓN (Transform)
        # ==========================================
        df_limpio = aplicar_transformaciones(df_crudo)
        
        # Preparación del buffer en memoria
        csv_buffer = io.StringIO()
        df_limpio.to_csv(csv_buffer, index=False)
        
        # ==========================================
        # FASE 3: CARGA (Load)
        # ==========================================
        nombre_archivo = key.split('/')[-1]
        nuevo_key = f"{PREFIX_DESTINO}limpio_{nombre_archivo}"
        
        s3_client.put_object(
            Bucket=bucket, 
            Key=nuevo_key, 
            Body=csv_buffer.getvalue()
        )
        
        logger.info(f"Pipeline ETL completado. Archivo exportado a: {nuevo_key}")
        return {"status": "success", "processed_file": nuevo_key}
        
    except Exception as e:
        logger.error(f"Fallo crítico en el pipeline ETL: {str(e)}", exc_info=True)
        raise e
