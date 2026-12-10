#!/usr/bin/env bash

set -euo pipefail
umask 077

IMAGE="oraculo-rag:f8c4826"
BASE_DIR="$HOME/oraculo-artifacts"

command -v docker >/dev/null
command -v gzip >/dev/null
command -v sha256sum >/dev/null

echo "Validando imagem Docker..."

docker image inspect "$IMAGE" \
    --format 'ID={{.Id}} OS={{.Os}} ARCH={{.Architecture}} USER={{.Config.User}}'

PLATFORM=$(docker image inspect "$IMAGE" \
    --format '{{.Os}}/{{.Architecture}}')

if [[ "$PLATFORM" != "linux/amd64" ]]; then
    echo "Arquitetura da imagem invalida."
    exit 1
fi

mkdir -p "$BASE_DIR"

OUTPUT_DIR=$(mktemp -d "$BASE_DIR/rag-f8c4826.XXXXXX")

ARCHIVE="oraculo-rag-f8c4826.tar.gz"

echo "Exportando imagem: $IMAGE"

docker save "$IMAGE" |
    gzip -c > "$OUTPUT_DIR/$ARCHIVE"

cd "$OUTPUT_DIR"

echo "Validando arquivo compactado..."

gzip -t "$ARCHIVE"

sha256sum "$ARCHIVE" > "$ARCHIVE.sha256"

sha256sum -c "$ARCHIVE.sha256"

echo
echo "EXPORTACAO CONCLUIDA"
echo "Diretorio: $OUTPUT_DIR"

ls -lh "$ARCHIVE" "$ARCHIVE.sha256"
