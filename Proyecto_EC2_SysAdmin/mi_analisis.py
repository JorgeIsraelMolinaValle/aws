"""
Módulo: procesamiento_datos.py
Descripción: Script optimizado para el procesamiento masivo de datos en entornos AWS EC2.
Autor: [Tu Nombre]
Fecha: 2026-05-20
"""

import logging
import time
import pandas as pd
import numpy as np
from pathlib import Path

# Configuración del logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

def generar_dataset(filas: int = 1_000_000) -> pd.DataFrame:
    """Genera un dataset sintético para pruebas de carga."""
    logger.info(f"Generando dataset de {filas} filas...")
    return pd.DataFrame(
        np.random.randn(filas, 5),
        columns=['Angulo_2Theta', 'Intensidad', 'Ruido', 'Pico', 'Error']
    )

def procesar_datos(df: pd.DataFrame, iteraciones: int = 5) -> pd.DataFrame:
    """Aplica transformaciones iterativas al dataset."""
    for i in range(iteraciones):
        logger.info(f"Ejecutando iteración {i + 1}/{iteraciones}...")
        df['Intensidad'] = df['Intensidad'] ** 2
        time.sleep(1)  # Simulación de carga
    return df

def main():
    try:
        data = generar_dataset()
        data_procesada = procesar_datos(data)
        
        output_path = Path("resultados_procesados.csv")
        data_procesada.to_csv(output_path, index=False)
        
        logger.info(f"Procesamiento completado con éxito. Archivo: {output_path.name}")
    except Exception as e:
        logger.error(f"Error crítico durante la ejecución: {e}")

if __name__ == "__main__":
    main()
