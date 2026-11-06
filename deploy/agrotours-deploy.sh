#!/usr/bin/env bash
# Instalado como root en /usr/local/bin/agrotours-deploy. El pipeline solo puede ejecutarlo, no modificarlo.
set -euo pipefail

APP_DIR=/opt/agrotours
PORT=8080
TIMEOUT=180

if [ "$#" -ne 1 ] || [[ ! "$1" =~ ^[0-9a-f]{40}$ ]]; then
  echo "Uso: agrotours-deploy <sha completo del commit>" >&2
  exit 1
fi
TAG="$1"

cd "$APP_DIR"

BACKEND_TAG="$TAG" docker compose pull backend

[ -f .env ] && cp -p .env .env.prev
echo "BACKEND_TAG=$TAG" > .env

docker compose up -d

# Cualquier respuesta HTTP (401, 404...) significa que Spring levanto.
for ((i = 0; i < TIMEOUT; i += 5)); do
  sleep 5
  code=$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/" || true)
  if [ "$code" != "000" ]; then
    echo "Backend arriba con $TAG (HTTP $code)"
    docker image prune -af --filter "until=168h" > /dev/null
    exit 0
  fi
done

echo "El backend no respondio en ${TIMEOUT}s." >&2
docker compose logs --tail 100 backend >&2
exit 1
