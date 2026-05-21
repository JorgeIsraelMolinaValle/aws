# Analytical Data Mart & Real-Time BI Integration (AWS RDS)

## Descripción General
Este repositorio documenta el diseño, aprovisionamiento e integración de un *Data Mart* relacional desplegado en la nube utilizando **Amazon RDS**. El sistema está diseñado específicamente para centralizar resultados analíticos estructurados (como datos de Difracción de Rayos X), proporcionando una arquitectura optimizada para el consumo de información en tiempo real a través de herramientas de *Business Intelligence* (BI).

## Stack Tecnológico y Arquitectura
*   **Capa de Almacenamiento:** Amazon RDS (PostgreSQL).
*   **Modelado de Datos:** Esquema relacional normalizado con soporte JSONB para metadatos flexibles.
*   **Gestión de Base de Datos:** DBeaver (Cliente SQL).
*   **Capa de Consumo (BI):** Power BI / Tableau (Conexión DirectQuery / Live Connection).
*   **Seguridad y Red:** AWS VPC, Security Groups (Inbound/Outbound rules).

## Procedimientos de Ingeniería Implementados

### 1. Aprovisionamiento Seguro e Infraestructura de Red
Se configuró una instancia administrada de PostgreSQL aislando el entorno mediante políticas estrictas de red. La conexión a la base de datos está protegida a nivel de cortafuegos en AWS:
- Se implementó un **Security Group** que deniega todo el tráfico entrante por defecto.
- Se configuró una regla *Inbound* específica para el puerto `5432` autorizando exclusivamente la dirección IP pública de la estación de análisis (*IP Whitelisting*), mitigando vectores de ataque externos.

### 2. Modelado y Optimización Estructural
El esquema de la base de datos fue diseñado priorizando la integridad referencial y el rendimiento analítico:
- **Restricciones (Constraints):** Implementación de claves primarias y foráneas (`ON DELETE CASCADE`), garantizando consistencia.
- **Tipos de Datos Avanzados:** Uso de campos `JSONB` para almacenar condiciones experimentales variables sin romper la estructura tabular.
- **Indexación:** Creación de índices B-Tree (`CREATE INDEX`) en las columnas utilizadas frecuentemente como filtros en los dashboards (fechas, códigos de proyecto y fases identificadas), reduciendo el costo computacional de las consultas.

### 3. Capa de Visualización (BI) y DirectQuery
Se estableció un flujo analítico directo entre el *Endpoint* de RDS y las herramientas de BI (Power BI/Tableau).
- **Estrategia de Conexión:** Se implementó el protocolo **DirectQuery**, descartando la importación de datos en caché (*Extract*).
- **Impacto del Diseño:** Esta topología asegura que cada filtro o interacción en el dashboard traduzca nativamente la acción a sentencias SQL que se ejecutan en AWS. El resultado es un análisis de tolerancia cero a la latencia de sincronización, vital para monitorear el procesamiento de datos científicos en tiempo real.

---
*Despliegue de infraestructura de datos orientada a la toma de decisiones en entornos de laboratorio.*
