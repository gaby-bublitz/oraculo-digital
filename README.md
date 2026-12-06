# frontend-flutter (placeholder)

Repositório futuro da equipe Flutter (Manuela Frazão de Oliveira).

Este placeholder existe apenas para reservar a estrutura local da preparação do hackathon. Nenhum código de negócio foi criado aqui — isso é responsabilidade da equipe Flutter, após o desafio ser apresentado.

Quando o repositório real for criado no GitLab:
- Usar o pipeline de referência em [../devops-infra/gitlab-ci/templates/gitlab-ci-flutter.yml](../devops-infra/gitlab-ci/templates/gitlab-ci-flutter.yml).
- Seguir a estratégia de branches descrita em [../CLAUDE.md](../CLAUDE.md).
- Decidir se o alvo é Web, Mobile ou ambos, e a versão do Flutter SDK — ver [../docs/checklist-decisoes-desafio.md](../docs/checklist-decisoes-desafio.md).
- Se Web: Docker + Nginx + deploy no EKS, igual aos backends.
