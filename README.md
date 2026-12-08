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

- [Diário de Bordo](diario-de-bordo.md)
- [Arquitetura preliminar](arquitetura.md)
- [Checklist inicial de decisões](checklist-decisoes-desafio.md)

## Responsabilidades

| Integrante | Responsabilidade |
|---|---|
| Gaby | Java - Autenticação e autorização |
| Vini | Java - Gestão de conhecimento |
| Pedro | C# - Chat |
| Manu | Flutter - Interface |
| Walquiria | Python RAG, banco de dados e DevOps compartilhado |
| Édina | DevOps compartilhado |

As atribuições de infraestrutura, segurança, automação,
CI/CD e Kubernetes são compartilhadas entre Walquiria e Édina.

## Situação técnica

### Infraestrutura validada anteriormente na AWS

- EC2 t3.large: 2 vCPUs e 8 GB de RAM.
- Infraestrutura provisionada com Terraform.
- Kubernetes K3s configurado com Ansible.
- PostgreSQL 16 com pgvector e PVC de 10 GiB.
- S3 privado, criptografado e versionado.
- Backup PostgreSQL com integridade validada.
- Ollama no Kubernetes com PVC de 15 GiB.
- BGE-M3 e Qwen 2.5 validados com inferência real.

### Desenvolvimento e automação

- Motor Python RAG implementado.
- 75 testes automatizados aprovados localmente.
- CI/CD Python com relatório JUnit.
- Build Docker e smoke test aprovados.
- Manifesto Kubernetes do RAG integrado na hml.
- Scripts de Secrets, exportação e deployment.
- Imagem Docker exportada com checksum SHA-256.
- Amazon Bedrock disponível como alternativa testada com mocks.
- Estrutura inicial Java revisada e integrada na hml.
- Ambiente de banco local disponível para a equipe.

### Pendências e impedimentos

- Restabelecimento do acesso autorizado à AWS.
- Reconfirmação da disponibilidade da infraestrutura.
- Transferência e implantação da imagem RAG no K3s.
- Configuração dos Secrets reais.
- Integração entre Java, C#, Python, Flutter e S3.
- Testes ponta a ponta do MVP.
- Validação de capacidade e observabilidade.

Durante o impedimento de acesso à AWS, as atividades
de desenvolvimento, automação e documentação continuam
localmente, sem provisionamento adicional.

## Convenções

- Branches principais: hml e main.
- Desenvolvimento em branches feature ou fix.
- Merge Request para hml com revisão e validação.
- Promoção para main após aprovação da entrega.
- Credenciais nunca devem ser versionadas.
- Utilizar exclusivamente dados fictícios no MVP.
