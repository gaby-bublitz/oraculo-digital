# Onboarding — frontend-flutter

Checklist geral (acessos, fluxo de branches, GitLab): ver o repositório `docs` (`onboarding-checklist.md`).

## Específico desta stack

1. Instalar Flutter 3.44 ou superior (Dart 3.12) para atender às dependências do projeto.
2. Clonar este repositório.
3. Executar `flutter pub get`, `flutter analyze` e `flutter test` para validar o projeto.
4. O alvo deste app é Web (`FLUTTER_TARGET=web`). Confirme com a equipe DevOps a versão do Flutter usada na CI antes de habilitar a pipeline.
5. Criar branch a partir de `hml`: `git checkout hml && git pull && git checkout -b feature/minha-tarefa`.
6. A pipeline permanece bloqueada até a equipe DevOps configurar as variáveis e reativar o Merge Gate. Depois disso, os jobs de validação, teste, build Web e segurança podem ser habilitados.

## Variáveis de CI pendentes (preencher no projeto GitLab, não no código)

- `ECR_REGISTRY`, `EKS_CLUSTER_NAME`, `APP_HEALTH_URL` — só se `FLUTTER_TARGET=web`.
- `AWS_CI_ROLE_ARN` — role OIDC criada pelo módulo `iam-oidc` (uma para `hml`, outra para `main`).

Nenhuma dessas variáveis deve ser preenchida com valor real neste repositório git — configurar em Settings > CI/CD > Variables do projeto GitLab.
