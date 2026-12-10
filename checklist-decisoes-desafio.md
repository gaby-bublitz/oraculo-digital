# Checklist de decisões — quando o desafio for apresentado

> Atualização de 08/12/2026: Checklist histórico anterior à apresentação do desafio. Consultar os requisitos e a arquitetura atual.

Decisões que dependem do problema de negócio e que **não** devem ser antecipadas. Preencher assim que o desafio for conhecido.

## Arquitetura

- [ ] Quais entidades/domínios o backend Java vai possuir?
- [ ] Quais entidades/domínios o backend C# vai possuir?
- [ ] Como Java e C# se comunicam (se precisarem)? Contrato REST/OpenAPI a versionar.
- [ ] Flutter será Web, Mobile ou ambos?
- [ ] Haverá necessidade real de banco de dados? Se sim, qual (RDS Postgres/MySQL, Aurora)? Quem é dono de quais tabelas?
- [ ] Haverá necessidade de armazenamento de objetos (S3)? Para quê?
- [ ] Há necessidade comprovada de mensageria, API Gateway ou service mesh? (padrão é não ter, só adicionar se o desafio exigir)

## Versões e dependências

- [ ] Versão definitiva do Spring Boot / JDK (decidir com Gabrielly e Vinicius, priorizando LTS sem CVEs conhecidas).
- [ ] Versão definitiva do .NET / ASP.NET Core (decidir com Pedro, mesmo critério).
- [ ] Versão definitiva do Flutter SDK (decidir com Manuela).

## Infraestrutura AWS

- [ ] Região AWS a usar (conforme disponibilidade na conta SENAC).
- [ ] Sizing do EKS (node group, tipos de instância permitidos pela conta compartilhada).
- [ ] Domínio/DNS a usar, se houver.
- [ ] Orçamento e quotas confirmados com a coordenação do hackathon antes do primeiro `apply`.

## Pipeline

- [ ] Gatilhos de deploy automático em HML confirmados com a equipe.
- [ ] Critério de promoção HML → PRD (quem autoriza).
- [ ] Necessidade de GitLab Runner dedicado (só se o endpoint do EKS exigir).

## Observabilidade

- [ ] Prometheus/Grafana serão instalados? Validar capacidade real do cluster antes.
- [ ] Quais métricas/health checks são críticos para a apresentação final.

Nenhum item desta lista deve ser decidido antecipadamente sem o desafio em mãos — isto é um roteiro de perguntas, não respostas prontas.
