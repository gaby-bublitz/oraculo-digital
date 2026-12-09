#!/usr/bin/env bash
set -euo pipefail

cluster=${1:-devops-app}
namespace=oraculo-local
k=(kubectl --context "kind-$cluster" -n "$namespace")

for deployment in postgres api-java rag-service; do
    "${k[@]}" rollout status "deployment/$deployment" --timeout=120s
done

check_http() {
    local service=$1 port=$2 endpoint=$3 expected=$4 response attempt
    local url="/api/v1/namespaces/$namespace/services/http:$service:$port/proxy/$endpoint"
    for attempt in {1..5}; do
        if response=$("${k[@]}" get --request-timeout=15s --raw "$url"); then
            break
        fi
        if ((attempt == 5)); then
            echo "Sem resposta de $service/$endpoint após $attempt tentativas." >&2
            return 1
        fi
        sleep 3
    done
    python3 -c '
import json
import sys

service, endpoint, expected = sys.argv[1:]
response = json.load(sys.stdin)
if response.get("status") != expected or (endpoint == "ready" and response.get("database") != "UP"):
    sys.exit(f"{service}/{endpoint}: resposta inesperada: {response}")
print(f"{service}/{endpoint}: {expected}")
' "$service" "$endpoint" "$expected" <<< "$response"
}

check_http api-java 8080 health UP
check_http api-java 8080 ready READY
check_http rag-service 8000 health UP
check_http rag-service 8000 ready READY

distance=$("${k[@]}" exec deployment/postgres -- sh -ec '
    psql -X -At -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" \
        -c "SELECT CAST(ARRAY[1,2,3] AS public.vector) OPERATOR(public.<->) CAST(ARRAY[1,2,4] AS public.vector)"
')
if [[ $distance != 1 ]]; then
    echo "Distância vetorial inesperada: $distance" >&2
    exit 1
fi
echo 'PostgreSQL: consulta pgvector validada.'
