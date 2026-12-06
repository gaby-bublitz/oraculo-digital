#!/usr/bin/env bash
# Validação estática local — não altera nada, não aplica nada, não precisa
# de credenciais AWS, não registra o GitLab Runner. Seguro para rodar sem
# autorização adicional.
set -euo pipefail
cd "$(dirname "$0")/.."

# Usa o virtualenv de desenvolvimento se existir (ansible-core/ansible-lint/
# yamllint nas versões pinadas em requirements-dev.txt); senão cai para o
# que estiver disponível no PATH.
VENV="$HOME/.venvs/hackathon-devops"
if [ -f "$VENV/bin/activate" ]; then
  # shellcheck disable=SC1091
  source "$VENV/bin/activate"
fi

echo "== terraform fmt -check =="
terraform fmt -check -recursive terraform/

echo "== terraform validate (core) =="
(cd terraform/environments/core && terraform init -backend=false -input=false >/dev/null && terraform validate)

echo "== kustomize build (hml/prd) =="
kubectl kustomize kubernetes/overlays/hml >/dev/null
kubectl kustomize kubernetes/overlays/prd >/dev/null

echo "== yamllint (.yamllint do projeto) =="
yamllint .

echo "== ansible-lint =="
(cd ansible && ansible-lint)

echo "== ansible-playbook --syntax-check (site.yml / preflight.yml x hml / prd) =="
(
  cd ansible
  for env in hml prd; do
    for pb in site.yml preflight.yml; do
      echo "-- $pb ($env) --"
      ansible-playbook --syntax-check -i "inventories/$env/hosts.yml" "playbooks/$pb"
    done
  done
)

echo "== ansible-inventory --graph (hml / prd) =="
(
  cd ansible
  for env in hml prd; do
    echo "-- $env --"
    ansible-inventory -i "inventories/$env/hosts.yml" --graph
  done
)

echo "== git diff --check =="
git diff --check

echo "Validação concluída sem erros."
