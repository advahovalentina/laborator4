#!/usr/bin/env bash
set -euo pipefail

IMAGE="apache2-php-mariadb"
CONTAINER="laborator4"

docker build -t "$IMAGE" .

# Если контейнер с таким именем уже есть — удалим
if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER}$"; then
  docker rm -f "$CONTAINER" >/dev/null 2>&1 || true
fi

# Папки на хосте для логов и wp-content
mkdir -p logs wp-content

docker run -d \
  --name "$CONTAINER" \
  -p 8000:80 \
  -v laborator4_db:/var/lib/mysql \
  -v "$(pwd)/logs:/var/log" \
  -v "$(pwd)/wp-content:/var/www/html/wordpress/wp-content" \
  "$IMAGE"

echo "Готово. Открой http://localhost:8000/"
