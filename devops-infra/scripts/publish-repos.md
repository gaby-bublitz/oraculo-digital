# Comandos para publicar os 5 repositórios no GitLab

**Não executar sem autorização explícita** (criação/push inicial de repositório remoto exige autorização da dupla DevOps — ver [restricoes-fase-atual.md](https://gitlab.com/devs2blu-hackathon-grupo-02/docs/-/blob/hml/restricoes-fase-atual.md)). Isto é documentação dos comandos, não um script automático.

Nota: os 5 repositórios do grupo já foram publicados em [devs2blu-hackathon-grupo-02](https://gitlab.com/devs2blu-hackathon-grupo-02). Este documento fica como referência para recriar o fluxo (ex.: em caso de necessidade de recuperação) — não precisa ser executado novamente em uso normal.

Pré-requisitos antes de rodar qualquer coisa abaixo:
- Os 5 projetos (`backend-java`, `backend-csharp`, `frontend-flutter`, `devops-infra`, `docs`) já criados, vazios, no grupo [devs2blu-hackathon-grupo-02](https://gitlab.com/devs2blu-hackathon-grupo-02) (via UI do GitLab ou `glab repo create`).
- Acesso de escrita confirmado (ver `docs/acessos-gitlab.md`, limite de 5 usuários ativos).
- Branches `hml` e `main` configuradas como protegidas no GitLab **depois** do primeiro push (push inicial precisa acontecer antes de proteger, senão nada entra).

## Por repositório (repetir trocando `<repo>`)

```bash
cd <repo>   # ex.: backend-java

git init -b main
git add .
git commit -m "chore: estrutura inicial de preparação do hackathon"
git branch hml

git remote add origin https://gitlab.com/devs2blu-hackathon-grupo-02/<repo>.git
git push -u origin main
git push -u origin hml
```

## Depois do push inicial (na UI do GitLab, por repositório)

1. Settings > Repository > Protected branches: proteger `main` e `hml` (Allowed to push: No one / Maintainers apenas via MR; Allowed to force push: desligado).
2. Settings > Merge requests > Merge checks: habilitar "Pipelines must succeed" e "All threads must be resolved".
3. Settings > General > Default branch: definir `hml` como branch padrão para novos MRs de desenvolvimento (produção continua sendo `main`).
4. Settings > CI/CD > Variables: preencher `AWS_CI_ROLE_ARN`, `ECR_REGISTRY`, `EKS_CLUSTER_NAME`, `APP_HEALTH_URL` conforme a saída real do Terraform (`devops-infra/terraform/environments/core`) — nunca commitar esses valores no código.

## Ordem sugerida

1. `devops-infra` primeiro (os outros repositórios fazem `include:` dos templates de CI dele via referência de projeto).
2. `docs` (sem dependências).
3. `backend-java`, `backend-csharp`, `frontend-flutter`, em qualquer ordem.
