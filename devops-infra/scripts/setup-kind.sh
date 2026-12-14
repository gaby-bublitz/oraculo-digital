#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
cluster=${1:-devops-app}
namespace=oraculo-local
context=kind-$cluster
chart=deploy/helm/oraculo
export KIND_EXPERIMENTAL_PROVIDER=docker

for tool in docker kind kubectl helm openssl python3; do
    command -v "$tool" >/dev/null || { echo "Ferramenta ausente: $tool" >&2; exit 1; }
done
docker info >/dev/null

rendered=$(helm template oraculo "$chart" -n "$namespace" -f "$chart/values-local.yaml" \
    --show-only templates/deployment.yaml)
mapfile -t images < <(awk '/^[[:space:]]+image:/ { gsub(/"/, "", $2); print $2 }' <<< "$rendered" | sort -u)
if ((${#images[@]} == 0)); then
    echo 'Nenhuma imagem de aplicação encontrada no chart local.' >&2
    exit 1
fi

if ! kind get clusters | grep -Fx "$cluster" >/dev/null; then
    kind create cluster --name "$cluster" --wait 180s
fi
kind export kubeconfig --name "$cluster"
mapfile -t nodes < <(kind get nodes --name "$cluster")
if ((${#nodes[@]} == 0)); then
    echo "Nenhum nó encontrado para $cluster." >&2
    exit 1
fi
k=(kubectl --context "$context" -n "$namespace")
"${k[@]}" wait --for=condition=Ready node --all --timeout=120s

archive_dir=$(mktemp -d)
trap 'rm -f -- "$archive_dir/image.tar"; rmdir -- "$archive_dir"' EXIT
for image in "${images[@]}"; do
    missing=false
    for node in "${nodes[@]}"; do
        if ! docker exec "$node" crictl inspecti "$image" >/dev/null 2>&1; then
            missing=true
        fi
    done
    if [[ $missing == false ]]; then
        continue
    fi
    if docker image inspect "$image" >/dev/null 2>&1; then
        kind load docker-image "$image" --name "$cluster"
    elif command -v podman >/dev/null && podman image exists "$image"; then
        podman save --format docker-archive -o "$archive_dir/image.tar" "$image"
        kind load image-archive "$archive_dir/image.tar" --name "$cluster"
        rm -f -- "$archive_dir/image.tar"
    else
        echo "Imagem local ausente: $image. Consulte o README para prepará-la." >&2
        exit 1
    fi
done

if ! kubectl --context "$context" get namespace "$namespace" --ignore-not-found -o name | grep -q .; then
    kubectl --context "$context" create namespace "$namespace"
fi

ensure_secret() {
    local name=$1 key present
    shift
    present=$("${k[@]}" get secret "$name" --ignore-not-found -o name)
    if [[ -z $present ]]; then
        for key in "$@"; do
            printf '%s=%s\n' "$key" "$(openssl rand -hex 48)"
        done | "${k[@]}" create secret generic "$name" --from-env-file=/dev/stdin
    fi
    for key in "$@"; do
        present=$("${k[@]}" get secret "$name" -o "go-template={{if index .data \"$key\"}}yes{{end}}")
        if [[ $present != yes ]]; then
            echo "Chave ausente ou vazia em $name: $key" >&2
            return 1
        fi
    done
}

ensure_secret oraculo-secrets POSTGRES_PASSWORD APP_AUTH_PASSWORD APP_KNOWLEDGE_PASSWORD APP_RAG_PASSWORD APP_CHAT_PASSWORD
ensure_secret api-java-secrets JWT_SECRET RAG_JAVA_TOKEN JAVA_RAG_TOKEN
helm --kube-context "$context" upgrade --install oraculo "$chart" -n "$namespace" \
    -f "$chart/values-local.yaml" --wait --timeout 8m
bash scripts/smoke-kind.sh "$cluster"
