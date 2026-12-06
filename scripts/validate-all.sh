#!/usr/bin/env bash
# Validação estática local — não altera nada, não aplica nada, não precisa
# de credenciais AWS. Seguro para rodar sem autorização adicional.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "== terraform fmt -check =="
terraform fmt -check -recursive terraform/

echo "== terraform validate (core) =="
(cd terraform/environments/core && terraform init -backend=false -input=false >/dev/null && terraform validate)

echo "== kustomize build (hml/prd) =="
kubectl kustomize kubernetes/overlays/hml >/dev/null
kubectl kustomize kubernetes/overlays/prd >/dev/null

echo "== yaml syntax (python) =="
python3 -c "
import yaml, glob, sys
errors = []
for f in glob.glob('**/*.y*ml', recursive=True):
    if '.terraform' in f:
        continue
    try:
        with open(f) as fh:
            list(yaml.safe_load_all(fh))
    except Exception as e:
        errors.append((f, str(e)))
if errors:
    for f, e in errors:
        print('ERROR', f, e)
    sys.exit(1)
print('All YAML files parsed OK')
"

if command -v ansible-lint >/dev/null; then
  echo "== ansible-lint =="
  (cd ansible && ansible-lint playbooks/*.yml)
else
  echo "== ansible-lint não instalado — pulando (instalar exige autorização) =="
fi

echo "Validação concluída sem erros."
