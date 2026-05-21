# Serverless ETL Data Pipeline (AWS Lambda + S3)

## Descripción General
Implementación de un flujo de trabajo automatizado de Extracción, Transformación y Carga (ETL) basado en una arquitectura orientada a eventos (*Event-Driven*). Este microservicio procesa conjuntos de datos científicos y estructurales de forma asíncrona en cuanto son depositados en Amazon S3, eliminando la sobrecarga operativa mediante la computación *Serverless*.

## Arquitectura de la Solución
*   **Data Lake (Almacenamiento):** Amazon S3 estructurado en capas (capa *raw* en `datos-crudos/` y capa *trusted* en `datos-procesados/`).
*   **Cómputo (Serverless):** AWS Lambda (Runtime: Python 3.12).
*   **Dependencias de Entorno:** AWS Lambda Layers implementado para el manejo de los paquetes `pandas` y `numpy`.
*   **Orquestación:** S3 Event Notifications (*ObjectCreated* trigger).

### Flujo de Datos
`[Analista / Sistema] -> S3 (datos-crudos/) -> S3 Trigger -> AWS Lambda (ETL) -> S3 (datos-procesados/)`

## Lógica de Procesamiento (Transformaciones)
El script aplica limpieza de calidad de datos estándar:
1.  **Imputación y filtrado:** Eliminación estricta de registros con valores nulos (`NaN`).
2.  **Normalización de precisión:** Redondeo dinámico de todas las variables de punto flotante y enteras a 4 cifras decimales.
3.  **Deduplicación:** Purga de registros redundantes o duplicados.

## Seguridad e Infraestructura (IAM)
Para garantizar un entorno seguro y alineado con el **Principio de Menor Privilegio (PoLP)**, se descartó el uso de accesos globales. El rol de ejecución de la Lambda (Execution Role) posee una política restrictiva:
*   `s3:GetObject` autorizado únicamente sobre la ruta de origen (`arn:aws:s3:::<tu-bucket>/datos-crudos/*`).
*   `s3:PutObject` autorizado únicamente sobre la ruta de destino (`arn:aws:s3:::<tu-bucket>/datos-procesados/*`).

## Observabilidad y Monitoreo
Todas las ejecuciones, extracciones de metadatos y transformaciones están centralizadas a través del módulo nativo `logging`, y pueden ser auditadas en tiempo real mediante **Amazon CloudWatch Logs**.

---
*Mantenido y desarrollado para optimización de cargas de trabajo científicas.*
