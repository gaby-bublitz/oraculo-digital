# Integração entre os repositórios

Grupo GitLab: [devs2blu-hackathon-grupo-02](https://gitlab.com/devs2blu-hackathon-grupo-02)

| Repositório | Depende de | Fornece |
|---|---|---|
| [devops-infra](https://gitlab.com/devs2blu-hackathon-grupo-02/devops-infra) | nada (base) | Terraform (VPC/EKS/ECR/IAM-OIDC/ALB, único cluster compartilhado em `environments/core`), templates GitLab CI (`gitlab-ci/templates/`), base Kubernetes/Kustomize (`kubernetes/base`, `kubernetes/overlays`), observabilidade |
| [backend-java](https://gitlab.com/devs2blu-hackathon-grupo-02/backend-java) | `devops-infra` (CI templates, saídas Terraform) | imagem/deploy do serviço Java |
| [backend-csharp](https://gitlab.com/devs2blu-hackathon-grupo-02/backend-csharp) | `devops-infra` (CI templates, saídas Terraform) | imagem/deploy do serviço C# |
| [frontend-flutter](https://gitlab.com/devs2blu-hackathon-grupo-02/frontend-flutter) | `devops-infra` (CI templates, saídas Terraform, se Web) | imagem/deploy do frontend (se Web) |
| [docs](https://gitlab.com/devs2blu-hackathon-grupo-02/docs) | nada | documentação lida por todos os outros repositórios |

## Como cada app consome o devops-infra

Cada `.gitlab-ci.yml` de app faz `include:` dos templates de `devops-infra/gitlab-ci/templates/` via referência de projeto GitLab:

```yaml
include:
  - project: "devs2blu-hackathon-grupo-02/devops-infra"
    ref: hml
    file:
      - "/gitlab-ci/templates/stages.yml"
      - "/gitlab-ci/templates/security.yml"
      - "/gitlab-ci/templates/merge-gate.yml"
      - "/gitlab-ci/templates/deploy.yml"
      - "/gitlab-ci/templates/<stack>.yml"
```

As variáveis `ECR_REGISTRY`, `EKS_CLUSTER_NAME` e as roles OIDC (`AWS_CI_ROLE_ARN`) vêm das saídas do Terraform em `devops-infra/terraform/environments/core` e são configuradas manualmente como CI/CD variables em cada projeto de app — nunca commitadas.

Nos 3 repositórios de aplicação, a pipeline está atualmente bloqueada (`workflow: rules: when: never`) até que exista código de aplicação real — ver a seção "Pipeline de CI/CD" do `README.md` de cada um.

## Comunicação entre Java e C#

Ainda não definida — depende do desafio (ver `checklist-decisoes-desafio.md`). Quando decidida, documentar aqui o contrato REST/OpenAPI entre os dois backends.

## Fluxo de dependência de deploy

1. `devops-infra` provisiona VPC/EKS/ECR (quando autorizado).
2. Cada app publica sua imagem no ECR correspondente e faz deploy no mesmo cluster EKS, cada um no seu próprio Deployment/Service dentro dos namespaces `hml`/`prd` (ver `devops-infra/kubernetes/`).
3. Nenhum app deve alterar os manifests de outro app nem os módulos Terraform compartilhados sem coordenação com a dupla DevOps.
