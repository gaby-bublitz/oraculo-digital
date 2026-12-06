# Troubleshooting

Guia a preencher conforme problemas reais aparecerem — por ora, só os pontos já conhecidos pela experiência do Wal Tasks (sem copiar detalhes específicos daquele projeto).

## Pipeline falhando no stage `security`

- Verificar se é vulnerabilidade real (CRITICAL/HIGH) antes de qualquer tentativa de ajustar o scan — nunca abaixar severidade só para "passar verde".
- Relatórios ficam como artifact da pipeline (`trivy-fs-report.json`, `trivy-image-report.json`).

## `terraform validate`/`plan` falhando

- Confirmar `terraform init` rodado na pasta certa (`terraform/environments/core`).
- Módulos usam caminhos relativos (`../../modules/*`) — rodar sempre a partir de `environments/core`.

## Deploy não conecta ao EKS

- Confirmar `aws eks update-kubeconfig` rodou com a região e nome de cluster corretos (saídas do Terraform).
- Nunca abrir CIDR público para "resolver" conectividade — revisar Security Groups e rota primeiro.

## Runner GitLab não pega job

- Rodar `ansible/playbooks/preflight.yml` (somente leitura) para checar conectividade/pré-requisitos antes de qualquer alteração.
- Confirmar registro do runner (`gitlab-runner verify`) — registro é manual, não automatizado pelo Ansible (ver role `gitlab-runner`).
