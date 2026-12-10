# Integração entre os repositórios

Projeto: Oráculo Digital — Nuvme
Equipe: Deployers — Grupo 02
Atualização: 08/12/2026

## Repositórios

| Repositório | Responsabilidade | Dependências |
|---|---|---|
| devops-infra | Infraestrutura e automação | AWS e GitLab |
| backend-java | Autenticação e conhecimento | PostgreSQL, S3 e RAG |
| backend-csharp | Chat | Java e RAG |
| frontend-flutter | Interface | Java e C# |
| rag-service | Motor RAG | Java, PostgreSQL, Ollama e S3 |
| docs | Documentação e contratos | Todos os componentes |

## Infraestrutura adotada

- AWS us-east-1.
- EC2 t3.large com 8 GB de RAM.
- Kubernetes K3s.
- Namespace oraculo-dev.
- PostgreSQL 16 com pgvector.
- Ollama com armazenamento persistente.
- Amazon S3 privado e versionado.
- Acesso administrativo por AWS Session Manager.

Os templates EKS, ECR, OIDC e Kustomize permanecem
como referência técnica, sem provisionamento adicional.

## Comunicação entre serviços

| Origem | Destino | Finalidade |
|---|---|---|
| Flutter | Java | Autenticação e conhecimento |
| Flutter | C# | Chat |
| Java | RAG | Ingestão de documentos |
| RAG | Java | Validação de permissões |
| C# | RAG | Consulta semântica |
| RAG | PostgreSQL | Embeddings e ingestão |
| RAG | Ollama | Embeddings e geração |
| Java e RAG | S3 | Documentos |

A comunicação representa a arquitetura proposta.
A integração real permanece pendente.

## Endpoints internos do RAG

| Método | Endpoint | Finalidade |
|---|---|---|
| GET | /health | Disponibilidade da aplicação |
| GET | /ready | Disponibilidade do banco |
| POST | /internal/rag/ingest | Ingestão |
| POST | /internal/rag/query | Consulta semântica |

## Segurança e Secrets

| Variável | Finalidade |
|---|---|
| JAVA_RAG_TOKEN | Java para RAG |
| RAG_JAVA_TOKEN | RAG para Java |
| CSHARP_RAG_TOKEN | C# para RAG |
| APP_RAG_PASSWORD | Credencial PostgreSQL |

Secrets previstos no namespace oraculo-dev:

- postgres-credentials
- rag-service-tokens

A comunicação interna utiliza tokens de serviço
e JWT do usuário conforme os contratos.

Nenhuma credencial real deve ser versionada.

Consulta e ingestão permanecem desabilitadas
até a validação integrada.

## CI/CD

### DevOps Infra

- Pipeline de validação da infraestrutura.
- Manifestos Kubernetes versionados.
- Scripts de preparação do deployment.
- Alterações reais dependentes de autorização.

### Python RAG

- Pipeline em Merge Requests e atualizações da hml.
- Validação Python e OpenAPI.
- Execução automatizada dos testes.
- Relatório JUnit.
- 75 testes aprovados localmente.
- Sem deployment automático.

### Demais aplicações

As pipelines Java, C# e Flutter devem ser revisadas
conforme o desenvolvimento de cada aplicação.

## Fluxo de deployment do RAG

1. Validar código e testes.
2. Construir imagem Docker versionada.
3. Executar smoke test.
4. Exportar e compactar a imagem.
5. Validar checksum SHA-256.
6. Transferir a imagem para a EC2.
7. Configurar Secrets.
8. Validar dependências Kubernetes.
9. Importar imagem no containerd.
10. Aplicar manifesto.
11. Validar health e readiness.
12. Executar testes integrados.

## Scripts de infraestrutura

- scripts/create-rag-secrets.sh
- scripts/export-rag-image.sh
- scripts/deploy-rag.sh

A exportação Docker foi validada localmente.
Os scripts de Secrets e deployment ainda
dependem de validação funcional no Kubernetes.

## Governança

- Desenvolvimento em branches feature ou fix.
- Merge Requests direcionados para hml.
- Promoção para main após aprovação.
- Não alterar recursos de outros grupos.
- Atribuições DevOps compartilhadas entre
  Walquiria e Édina, sem hierarquia.
- Controle de custos e permissões AWS.
- Utilização exclusiva de dados fictícios.

## Documentação complementar

- [Arquitetura atual](arquitetura-atual.md)
- [Contratos de integração](contracts/README.md)
- [Modelo do banco](database/DER.md)
- [Plano de atuação DevOps](plano-atuacao-devops.md)
- [Diário de Bordo](diario-de-bordo.md)

## Situação atual

O acesso AWS encontra-se bloqueado.

O manifesto e os scripts RAG estão preparados,
mas o deployment real permanece pendente.

As atividades locais continuam sem alterações
na infraestrutura AWS existente.
