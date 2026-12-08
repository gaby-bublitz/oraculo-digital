#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")"

umask 077

if [ ! -f .env ]; then
    cat > .env <<ENV
POSTGRES_DB=oraculo_digital
POSTGRES_USER=postgres
POSTGRES_PASSWORD=$(openssl rand -hex 24)
POSTGRES_PORT=5432
APP_AUTH_PASSWORD=$(openssl rand -hex 24)
APP_KNOWLEDGE_PASSWORD=$(openssl rand -hex 24)
APP_RAG_PASSWORD=$(openssl rand -hex 24)
APP_CHAT_PASSWORD=$(openssl rand -hex 24)
ENV
    echo "Credenciais locais geradas."
else
    echo "Arquivo .env existente preservado."
fi

chmod 600 .env

docker compose config --quiet
docker compose up -d --wait
docker compose ps

echo "Banco Oraculo Digital inicializado."
