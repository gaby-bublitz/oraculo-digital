# Estratégia Git e fluxo de Merge Request

Válida para os 5 repositórios do grupo [devs2blu-hackathon-grupo-02](https://gitlab.com/devs2blu-hackathon-grupo-02): `backend-java`, `backend-csharp`, `frontend-flutter`, `devops-infra`, `docs`.

## Branches permanentes

Duas apenas, em todo repositório, ambas protegidas (sem push direto, sem force push):

- `hml` — homologação. Branch padrão para abrir Merge Requests de desenvolvimento.
- `main` — produção.

Nenhuma outra branch é permanente. `hml` e `main` nunca são excluídas.

## Fluxo de trabalho

1. Criar uma branch temporária a partir de `hml`, com prefixo pelo tipo de mudança: `feature/*`, `fix/*`, `hotfix/*` ou `docs/*`.
2. Trabalhar e commitar nessa branch.
3. Abrir Merge Request para `hml`.
4. Aguardar a pipeline do commit mais recente passar e resolver todas as discussões obrigatórias.
5. Após o merge em `hml` (e validação em homologação), abrir Merge Request de `hml` para `main`.
6. Branches temporárias são excluídas após a integração — `hml` e `main` nunca.

## Merge Gate (fail-closed)

O merge só é liberado quando, simultaneamente:

- A pipeline do commit mais recente está aprovada (não uma execução antiga).
- Todos os jobs obrigatórios passaram.
- Relatórios (segurança, testes) estão disponíveis.
- Não há conflitos com a branch de destino.
- Todas as discussões foram resolvidas.
- A política de segurança do grupo foi atendida.

Nunca ocultar vulnerabilidades ou usar `allow_failure` para forçar uma pipeline verde artificialmente.

**Exceção temporária:** `docs` (repositório só documental, sem `.gitlab-ci.yml`) e os 3 repositórios de aplicação (enquanto a pipeline estiver bloqueada por `workflow: rules: when: never`, por ainda não existir código real) têm "Pipelines must succeed before merging can happen" desligado em Settings > Merge requests > Merge checks — sem isso, nenhum Merge Request nesses repositórios conseguiria ser mesclado, já que nenhum pipeline chega a ser criado. `devops-infra` mantém essa exigência sempre ligada. Ao reativar a pipeline de qualquer um dos 3 repositórios de aplicação, é obrigatório marcar essa opção de novo.

## Estágios de pipeline (quando a aplicação tiver código real)

`Validate → Test → Build → Security → Code Review → Merge Gate → Publish → Deploy → Smoke Test`

Os templates reutilizáveis desses estágios ficam em [devops-infra/gitlab-ci/templates/](https://gitlab.com/devs2blu-hackathon-grupo-02/devops-infra/-/tree/hml/gitlab-ci/templates) e são incluídos por cada repositório de aplicação via `include: project:`.

## Plano GitLab (Free) e acesso de escrita

O plano usado limita usuários ativos com acesso de escrita simultâneo. Processo de rotação de acesso, critérios e pendências de validação: ver [acessos-gitlab.md](acessos-gitlab.md).
