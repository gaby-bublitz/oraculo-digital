#!/usr/bin/env bash

set -euo pipefail

NAMESPACE="oraculo-dev"
IMAGE="docker.io/library/oraculo-rag:f8c4826"
ARCHIVE="oraculo-rag-f8c4826.tar.gz"

EXPECTED_ID="sha256:51aea9ca531ce7f8e065389f78ca9208b65664e1188637a618e7a3004f5248df"

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
MANIFEST="$ROOT_DIR/kubernetes/shared-dev/rag/rag.yaml"

if [[ $# -ne 2 ]]; then
    echo "Uso: $0 <diretorio-da-imagem> <nome-do-node>"
    exit 1
fi

ARTIFACT_DIR=$(realpath "$1")
EXPECTED_NODE="$2"

if [[ "$EUID" -ne 0 ]]; then
    echo "Execute com sudo no servidor K3s autorizado."
    exit 1
fi

command -v k3s >/dev/null
command -v python3 >/dev/null
command -v gzip >/dev/null
command -v sha256sum >/dev/null

KUBECTL=(
    k3s kubectl
    --kubeconfig /etc/rancher/k3s/k3s.yaml
)

echo "===== VALIDACAO DOS ARQUIVOS ====="

test -f "$MANIFEST"
test -f "$ARTIFACT_DIR/$ARCHIVE"
test -f "$ARTIFACT_DIR/$ARCHIVE.sha256"

(
    cd "$ARTIFACT_DIR"
    gzip -t "$ARCHIVE"
    sha256sum -c "$ARCHIVE.sha256"
)

echo "===== VALIDACAO DO CLUSTER ====="

"${KUBECTL[@]}" get nodes

NODE=$("${KUBECTL[@]}" get nodes \
    -o jsonpath='{.items[*].metadata.name}')

if [[ "$NODE" != "$EXPECTED_NODE" ]]; then
    echo "Node inesperado ou cluster com multiplos nodes."
    exit 1
fi

"${KUBECTL[@]}" wait \
    --for=condition=Ready \
    "node/$EXPECTED_NODE" \
    --timeout=60s

"${KUBECTL[@]}" get namespace "$NAMESPACE"

echo "===== VALIDACAO DAS DEPENDENCIAS ====="

"${KUBECTL[@]}" -n "$NAMESPACE" \
    get service postgres ollama

"${KUBECTL[@]}" -n "$NAMESPACE" \
    rollout status statefulset/postgres \
    --timeout=120s

"${KUBECTL[@]}" -n "$NAMESPACE" \
    rollout status deployment/ollama \
    --timeout=120s

HAS_PASSWORD=$("${KUBECTL[@]}" -n "$NAMESPACE" \
    get secret postgres-credentials \
    -o go-template='{{if index .data "APP_RAG_PASSWORD"}}yes{{else}}no{{end}}')

if [[ "$HAS_PASSWORD" != "yes" ]]; then
    echo "Chave APP_RAG_PASSWORD ausente ou vazia."
    exit 1
fi

echo "Secret PostgreSQL validado sem exibir credenciais."

echo "===== VALIDACAO DO MANIFESTO ====="

"${KUBECTL[@]}" -n "$NAMESPACE" \
    apply --dry-run=server --validate=strict \
    -f "$MANIFEST"

echo
echo "Node: $EXPECTED_NODE"
echo "Namespace: $NAMESPACE"
echo "Imagem: $IMAGE"

read -r -p "Confirma o deployment do RAG? [s/N]: " CONFIRM

if [[ "$CONFIRM" != "s" ]]; then
    echo "Deployment cancelado."
    exit 0
fi

echo "===== IMPORTACAO DA IMAGEM ====="

gzip -dc "$ARTIFACT_DIR/$ARCHIVE" |
    k3s ctr -n k8s.io images import -

ACTUAL_ID=$(k3s crictl inspecti "$IMAGE" |
    python3 -c 'import json,sys; print(json.load(sys.stdin)["status"]["id"])')

if [[ "$ACTUAL_ID" != "$EXPECTED_ID" ]]; then
    echo "Identificador da imagem divergente."
    exit 1
fi

echo "Imagem validada no containerd."

echo "===== DEPLOYMENT DO RAG ====="

"${KUBECTL[@]}" -n "$NAMESPACE" \
    apply -f "$MANIFEST"

"${KUBECTL[@]}" -n "$NAMESPACE" \
    rollout status deployment/rag-service \
    --timeout=300s

echo "===== VALIDACAO DOS RECURSOS ====="

"${KUBECTL[@]}" -n "$NAMESPACE" \
    get deployment,service rag-service

"${KUBECTL[@]}" -n "$NAMESPACE" \
    get pods -l app=rag-service -o wide

echo "===== HEALTH E READINESS ====="

"${KUBECTL[@]}" -n "$NAMESPACE" \
    exec deployment/rag-service -- python -c '
import urllib.request

for endpoint in ("health", "ready"):
    url = f"http://127.0.0.1:8000/{endpoint}"
    with urllib.request.urlopen(url, timeout=10) as response:
        print(endpoint, response.status, response.read().decode())
'

echo "DEPLOYMENT RAG CONCLUIDO COM SUCESSO"
