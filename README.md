# backend-java

Repositório do backend Java do Grupo 02 (Hackathon SENAC).

## Objetivo

Serviço de backend em Spring Boot. O problema de negócio ainda não foi apresentado: este repositório ainda não contém entidades, contratos de API ou regras de negócio — apenas a estrutura de preparação (pipeline de CI/CD e documentação).

## Equipe responsável

Gabrielly Francini Bublitz, Vinicius Siqueira.

## Stack prevista

Spring Boot / JDK — versão LTS a definir com a equipe (sem CVEs conhecidas) assim que o desafio for conhecido. Ver [checklist de decisões](https://gitlab.com/devs2blu-hackathon-grupo-02/docs/-/blob/hml/checklist-decisoes-desafio.md).

## Clonar o repositório

```bash
git clone git@gitlab.com:devs2blu-hackathon-grupo-02/backend-java.git
```

## Branches e fluxo de Merge Request

`hml` (homologação) e `main` (produção) são as únicas branches permanentes, ambas protegidas — sem push direto, sem force push.

```bash
git checkout hml
git pull
git checkout -b feature/nome-da-mudanca
# ... commits ...
git push -u origin feature/nome-da-mudanca
```

Em seguida, abrir um Merge Request para `hml` na UI do GitLab. Depois de validado em homologação, um segundo MR promove `hml` para `main`. Detalhes completos (tipos de branch, Merge Gate, critérios de aprovação) em [estrategia-git.md](https://gitlab.com/devs2blu-hackathon-grupo-02/docs/-/blob/hml/estrategia-git.md), no repositório `docs`.

## Documentação compartilhada

Arquitetura, onboarding, gestão de acessos e restrições da fase atual ficam no repositório [docs](https://gitlab.com/devs2blu-hackathon-grupo-02/docs).

## Pipeline de CI/CD

O `.gitlab-ci.yml` já inclui os templates reutilizáveis de [devops-infra/gitlab-ci/templates/](https://gitlab.com/devs2blu-hackathon-grupo-02/devops-infra/-/tree/hml/gitlab-ci/templates) (`stages`, `security`, `merge-gate`, `deploy`, `java`), mas a pipeline está **intencionalmente bloqueada** (`workflow: rules: when: never`) enquanto não há código de aplicação real — isso evita execuções sobre um repositório vazio.

Para reativar a pipeline quando o código real existir: remover o bloco `workflow` no topo do `.gitlab-ci.yml`. Os templates incluídos já estão prontos e não exigem nenhuma outra mudança.

**Importante:** enquanto a pipeline está bloqueada, o projeto permite Merge Request sem pipeline (`allow_merge_on_skipped_pipeline` habilitado nas configurações do GitLab) — exceção temporária, só para este período sem código de aplicação. Ao reativar a pipeline acima, é **obrigatório** também desligar essa opção em Settings > Merge requests > Merge checks (desmarcar "Pipelines must succeed before merging can happen" e marcar de novo para desmarcar o sub-item "Skipped pipelines are considered successful"), restaurando o Merge Gate obrigatório.

## Status atual

Aguardando a apresentação oficial do desafio. Nenhuma decisão de negócio, versão de dependência ou contrato de API deve ser antecipada — ver [checklist de decisões](https://gitlab.com/devs2blu-hackathon-grupo-02/docs/-/blob/hml/checklist-decisoes-desafio.md).
