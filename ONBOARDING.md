# Onboarding — frontend-flutter

Checklist geral (acessos, fluxo de branches, GitLab): ver o repositório `docs` (`onboarding-checklist.md`).

## Específico desta stack

1. Instalar Flutter SDK (versão definitiva a confirmar — ver `docs/checklist-decisoes-desafio.md` no repo `docs`).
2. Clonar este repositório.
3. `flutter pub get && flutter analyze` para confirmar que o toolchain está correto.
4. Decidir/confirmar `FLUTTER_TARGET` (web ou mobile) com a equipe DevOps antes de habilitar o job de build no `.gitlab-ci.yml`.
5. Criar branch a partir de `hml`: `git checkout hml && git pull && git checkout -b feature/minha-tarefa`.
6. A pipeline roda automaticamente: validate → test → build (se web) → security. Deploy e smoke test só acontecem após merge em `hml`/`main`, e só se o alvo for Web.

## Variáveis de CI pendentes (preencher no projeto GitLab, não no código)

- `ECR_REGISTRY`, `EKS_CLUSTER_NAME`, `APP_HEALTH_URL` — só se `FLUTTER_TARGET=web`.
- `AWS_CI_ROLE_ARN` — role OIDC criada pelo módulo `iam-oidc` (uma para `hml`, outra para `main`).

Nenhuma dessas variáveis deve ser preenchida com valor real neste repositório git — configurar em Settings > CI/CD > Variables do projeto GitLab.
