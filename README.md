# Oráculo Digital — Hackathon SENAC

Equipe: Deployers — Grupo 02
Atualização: 08/12/2026

Solução de conhecimento corporativo utilizando
inteligência artificial, recuperação semântica,
controle de acesso e rastreabilidade das evidências.

## Repositórios

- [Backend Java](https://gitlab.com/devs2blu-hackathon-grupo-02/backend-java)
- [Backend C#](https://gitlab.com/devs2blu-hackathon-grupo-02/backend-csharp)
- [Frontend Flutter](https://gitlab.com/devs2blu-hackathon-grupo-02/frontend-flutter)
- [Python RAG](https://gitlab.com/devs2blu-hackathon-grupo-02/rag-service)
- [DevOps Infra](https://gitlab.com/devs2blu-hackathon-grupo-02/devops-infra)
- [Documentação](https://gitlab.com/devs2blu-hackathon-grupo-02/docs)

## Requisitos e regras de negócio

Documentos propostos para validação coletiva:

- [Requisitos funcionais](requirements/RF.md)
- [Requisitos não funcionais](requirements/RNF.md)
- [Regras de negócio](requirements/REGRAS_DE_NEGOCIO.md)
- [Matriz de rastreabilidade](requirements/MATRIZ_RASTREABILIDADE.md)
- [Plano de contingência](requirements/PLANO_CONTINGENCIA.md)

## Arquitetura e integração

- [Arquitetura atual](arquitetura-atual.md)
- [Contratos de integração](contracts/README.md)
- [Diagrama entidade-relacionamento](database/DER.md)
- [Dicionário de dados](database/DATA_DICTIONARY.md)
- [Integração dos repositórios](integracao-repositorios.md)

## DevOps e governança

- [Estratégia Git](estrategia-git.md)
- [Plano de atuação DevOps](plano-atuacao-devops.md)
- [Onboarding](onboarding-checklist.md)
- [Gestão de acessos GitLab](acessos-gitlab.md)
- [Restrições e autorizações](restricoes-fase-atual.md)

## Histórico da preparação

- [Arquitetura preliminar](arquitetura.md)
- [Checklist inicial de decisões](checklist-decisoes-desafio.md)

## Responsabilidades

| Integrante | Responsabilidade |
|---|---|
| Gaby | Java - Autenticação e autorização |
| Vini | Java - Gestão de conhecimento |
| Pedro | C# - Chat |
| Manu | Flutter - Interface |
| Walquiria | DevOps, banco de dados e Python RAG |
| Édina | DevOps, CI/CD e Kubernetes |

## Situação técnica

- Infraestrutura AWS provisionada com Terraform.
- Kubernetes K3s configurado com Ansible.
- PostgreSQL 16 com pgvector.
- S3 privado, criptografado e versionado.
- Ambiente de banco local disponível para a equipe.
- Motor RAG validado com Ollama.
- Amazon Bedrock preparado e testado com mocks.
- 73 testes automatizados aprovados no RAG.
- Integração completa entre aplicações pendente.
- Liberação do Bedrock e ampliação da EC2 em avaliação.

## Convenções

- Branches principais: hml e main.
- Desenvolvimento em branches feature ou fix.
- Merge Request para hml com revisão e validação.
- Promoção para main após aprovação da entrega.
- Credenciais nunca devem ser versionadas.
- Utilizar exclusivamente dados fictícios no MVP.
