# docs — Hackathon SENAC Grupo 02

Documentação compartilhada da preparação do Grupo 02: arquitetura, onboarding, plano de atuação DevOps, checklist de decisões do desafio e gestão de acessos GitLab.

Este repositório é só documentação — não contém código de aplicação nem infraestrutura executável (isso está em `backend-java`, `backend-csharp`, `frontend-flutter` e `devops-infra`, cada um em seu próprio repositório no grupo [devs2blu-hackathon-grupo-02](https://gitlab.com/devs2blu-hackathon-grupo-02)).

## Índice

- [arquitetura.md](arquitetura.md) — visão preliminar da arquitetura (nada definitivo até o desafio ser apresentado)
- [estrategia-git.md](estrategia-git.md) — branches, fluxo de Merge Request e Merge Gate, válido para os 5 repositórios
- [restricoes-fase-atual.md](restricoes-fase-atual.md) — o que pode ser feito livremente e o que exige autorização explícita da dupla DevOps nesta fase
- [onboarding-checklist.md](onboarding-checklist.md) — checklist para qualquer novo integrante
- [plano-atuacao-devops.md](plano-atuacao-devops.md) — coordenação compartilhada entre Walquiria e Édina
- [checklist-decisoes-desafio.md](checklist-decisoes-desafio.md) — perguntas a responder quando o desafio chegar
- [acessos-gitlab.md](acessos-gitlab.md) — gestão do limite de 5 usuários ativos com acesso de escrita
- [integracao-repositorios.md](integracao-repositorios.md) — como os 5 repositórios do grupo se relacionam

## Convenções

Estratégia de branches detalhada em [estrategia-git.md](estrategia-git.md): `hml` e `main`, protegidas, sem push direto. Alterações de documentação passam por `docs/*` → MR para `hml` → MR para `main`, como qualquer outra mudança.
