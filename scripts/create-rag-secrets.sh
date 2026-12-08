#!/usr/bin/env bash

set +x
set -euo pipefail

NAMESPACE="oraculo-dev"
SECRET_NAME="rag-service-tokens"

if [[ $# -ne 1 ]]; then
    echo "Uso: $0 <kubernetes-context>"
    exit 1
fi

CONTEXT="$1"

if command -v kubectl >/dev/null 2>&1; then
    KUBECTL=(kubectl)
elif command -v k3s >/dev/null 2>&1; then
    KUBECTL=(k3s kubectl)
else
    echo "kubectl ou k3s nao encontrado."
    exit 1
fi

KUBECTL+=(--context "$CONTEXT")

command -v python3 >/dev/null

"${KUBECTL[@]}" get namespace "$NAMESPACE" \
    >/dev/null

echo "Contexto: $CONTEXT"
echo "Namespace: $NAMESPACE"
echo "Secret: $SECRET_NAME"

read -r -p "Confirma a criacao? [s/N]: " CONFIRM

if [[ "$CONFIRM" != "s" ]]; then
    echo "Operacao cancelada."
    exit 0
fi

trap 'unset JAVA_RAG_TOKEN RAG_JAVA_TOKEN CSHARP_RAG_TOKEN' EXIT

read -r -s -p "JAVA_RAG_TOKEN: " JAVA_RAG_TOKEN
echo

read -r -s -p "RAG_JAVA_TOKEN: " RAG_JAVA_TOKEN
echo

read -r -s -p "CSHARP_RAG_TOKEN: " CSHARP_RAG_TOKEN
echo

if [[ ${#JAVA_RAG_TOKEN} -lt 32 ||
      ${#RAG_JAVA_TOKEN} -lt 32 ||
      ${#CSHARP_RAG_TOKEN} -lt 32 ]]; then
    echo "Os tokens devem possuir pelo menos 32 caracteres."
    exit 1
fi

if [[ "$JAVA_RAG_TOKEN" == "$RAG_JAVA_TOKEN" ||
      "$JAVA_RAG_TOKEN" == "$CSHARP_RAG_TOKEN" ||
      "$RAG_JAVA_TOKEN" == "$CSHARP_RAG_TOKEN" ]]; then
    echo "Os tokens devem ser diferentes."
    exit 1
fi

printf '%s\0' \
    "$JAVA_RAG_TOKEN" \
    "$RAG_JAVA_TOKEN" \
    "$CSHARP_RAG_TOKEN" |
python3 -c '
import sys
import json
import base64

values = sys.stdin.buffer.read().split(b"\0")[:-1]

keys = [
    "JAVA_RAG_TOKEN",
    "RAG_JAVA_TOKEN",
    "CSHARP_RAG_TOKEN",
]

assert len(values) == len(keys)

secret = {
    "apiVersion": "v1",
    "kind": "Secret",
    "metadata": {
        "name": "rag-service-tokens",
        "namespace": "oraculo-dev",
    },
    "type": "Opaque",
    "data": {
        key: base64.b64encode(value).decode()
        for key, value in zip(keys, values)
    },
}

print(json.dumps(secret))
' | "${KUBECTL[@]}" \
    --namespace "$NAMESPACE" \
    create -f -

echo "Secret criado com sucesso."
