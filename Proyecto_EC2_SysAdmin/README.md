# Cloud Data Processor: Despliegue en AWS EC2

## Descripción General
Este repositorio contiene una solución de ingeniería de datos diseñada para ejecutarse en entornos de cómputo en la nube (IaaS). El objetivo es automatizar el procesamiento intensivo de datos en una instancia **Amazon EC2**, asegurando la escalabilidad y la eficiencia mediante el uso de entornos virtuales y gestión de procesos persistentes.

## Stack Tecnológico
*   **Cloud Provider:** AWS (Elastic Compute Cloud - EC2).
*   **OS:** Ubuntu 24.04 LTS.
*   **Lenguaje:** Python 3.12.
*   **Bibliotecas:** `pandas`, `numpy`.
*   **Herramientas de Administración:** `tmux` (gestión de sesiones), `scp` (transferencia segura).

## Guía de Despliegue

### 1. Configuración del Entorno Remoto
Tras acceder a la instancia, asegúrese de preparar el entorno virtual para aislar las dependencias:

```bash
# Actualizar el sistema e instalar dependencias
sudo apt update && sudo apt install python3-venv -y

# Crear y activar entorno virtual
python3 -m venv venv
source venv/bin/activate

# Instalar requisitos
pip install pandas numpy
