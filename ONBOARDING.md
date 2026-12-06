# Onboarding — backend-java

Checklist geral (acessos, fluxo de branches, GitLab): ver o repositório `docs` (`onboarding-checklist.md`).

## Específico desta stack

1. Instalar JDK (versão definitiva a confirmar — ver `docs/checklist-decisoes-desafio.md` no repo `docs`) e Maven.
2. Clonar este repositório.
3. `mvn -B validate` para confirmar que o toolchain está correto.
4. Criar branch a partir de `hml`: `git checkout hml && git pull && git checkout -b feature/minha-tarefa`.
5. A pipeline (`.gitlab-ci.yml`) roda automaticamente: validate → test → build → security. Deploy e smoke test só acontecem após merge em `hml`/`main`.

## Variáveis de CI pendentes (preencher no projeto GitLab, não no código)

- `ECR_REGISTRY`, `EKS_CLUSTER_NAME`, `APP_HEALTH_URL` — vêm das saídas do Terraform do `devops-infra`.
- `AWS_CI_ROLE_ARN` — role OIDC criada pelo módulo `iam-oidc` (uma para `hml`, outra para `main`).

Nenhuma dessas variáveis deve ser preenchida com valor real neste repositório git — configurar em Settings > CI/CD > Variables do projeto GitLab.
