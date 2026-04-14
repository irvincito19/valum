#!/bin/bash

# --- Script de Despliegue Automático para VALUM ---
# Este script optimiza el proceso de actualización en el servidor VPS.

echo "¡VAMOS VALUM! Iniciando proceso de despliegue..."

# 1. Asegurar que estamos en el directorio correcto
# CD_PATH=$(dirname "$0")
# cd "$CD_PATH"

# 2. Descargar últimos cambios (Suele usarse si usas Git)
# echo "📥 Obteniendo cambios de Git..."
# git pull origin main

# 3. Detener contenedores actuales para liberar RAM
echo "¡VAMOS VALUM! Deteniendo contenedores para liberar recursos..."
docker compose down

# 4. Construir e iniciar en segundo plano
echo "¡VAMOS VALUM! Construyendo y levantando servicios..."
docker compose up --build -d

# 5. Limpiar imágenes huérfanas o antiguas para ahorrar espacio (Crucial en VPS de 2GB)
echo "¡VAMOS VALUM! Limpiando imágenes antiguas y caché..."
docker image prune -f

# 6. Esperar a que el backend esté listo
echo "¡VAMOS VALUM! Esperando a que el backend inicie..."
sleep 5

# 7. Ejecutar semilla si es necesario (Opcional, descomentar si se desea resetear)
echo "¡VAMOS VALUM! Ejecutando base de datos inicial..."
docker compose exec backend python seed.py

# 8. Verificar estado de los contenedores
echo "¡VAMOS VALUM! Estado de los servicios:"
docker compose ps

echo "¡VAMOS VALUM! ¡Despliegue completado con éxito!"
echo "Accede a: https://valum.irisvisual.com"
echo "Backend: http://localhost:3012"
echo "Frontend: http://localhost:3013"
echo "Usuario: admin / Contraseña: admin123"
