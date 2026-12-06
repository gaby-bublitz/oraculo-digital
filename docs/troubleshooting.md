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
- Confirmar registro do runner (`gitlab-runner verify`) — registro é manual, não automatizado pelo Ansible (ver role `gitlab_runner`).

## `CryptographyDeprecationWarning: DSA is deprecated` ao rodar qualquer comando `ansible*`

Aviso real, visto ao rodar `ansible`/`ansible-lint`/`ansible-playbook` com `ansible-core` 2.21.7 + `cryptography` 51.0.1 neste virtualenv.

**Causa:** o módulo interno `ansible._internal._ssh._ssh_agent` importa, na carga do pacote, o suporte a chaves DSA do `cryptography` para poder negociar com um ssh-agent que ofereça esse algoritmo — e a biblioteca `cryptography` já marca DSA como depreciado. O aviso dispara só por **importar** `ansible`, antes de qualquer tarefa real rodar.

**Por que não é tratado como problema deste projeto:**
- Nenhum inventário, role ou playbook aqui usa ou gera chaves DSA — `ansible/inventories/*/hosts.yml` não tem hosts reais, e nenhuma role cria chaves SSH.
- É um aviso de depreciação de uma dependência de terceiros (`cryptography`) disparado por código interno do `ansible-core`, não algo configurável pelo projeto.
- Vai desaparecer quando o `ansible-core` migrar essa importação para não carregar DSA incondicionalmente, ou quando `cryptography` remover o suporte (nesse ponto o `ansible-core` precisará ter se adaptado).

**O que NÃO fazer:** não editar arquivos dentro de `ansible/_internal/` no virtualenv (é código de terceiros, uma alteração dessas se perde no próximo `pip install`/upgrade), e não adicionar um filtro global de warnings (`PYTHONWARNINGS=ignore` ou `warnings.filterwarnings` genérico) — isso esconderia também avisos de depreciação futuros e relevantes.

**Mitigação aceitável, se o ruído incomodar no log da pipeline:** filtrar só esta mensagem específica, não a classe inteira, por exemplo `export PYTHONWARNINGS="ignore::CryptographyDeprecationWarning:ansible._internal._ssh._ssh_agent"` antes de rodar os comandos `ansible*` — não foi aplicado neste repositório porque o aviso não afeta o resultado de nenhuma validação (`ansible-lint`, `yamllint`, `--syntax-check` seguem retornando sucesso com o aviso presente).
