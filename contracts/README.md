# Oráculo Digital - Contratos de Integração

Equipe: Deployers - Grupo 02
Versão: 1.1
Status: proposta para validação da equipe

## Serviços locais

| Serviço | Porta | Responsável |
|---------|-------|-------------|
| Java | 8080 | Gaby e Vini |
| C# | 8081 | Pedro |
| Python RAG | 8000 | Walquiria |
| PostgreSQL | 5432 | Walquiria |
| Flutter | A definir | Manu |

## Java - Autenticação

- POST /api/auth/login
- GET /api/users/me
- POST /api/users
- GET /internal/access/sources

Responsável: Gaby, em conjunto com Vini
na autorização de fontes.

## Java - Conhecimento

- POST /api/sources/upload
- GET /api/sources
- POST /api/knowledge
- GET /internal/sources/{source_id}/versions/{source_version_id}
  (contrato proposto para integração com RAG)

Responsável: Vini.

## C# - Chat

- POST /api/chat/ask
- GET /api/chat/history (opcional)

Responsável: Pedro.

Exemplo de pergunta:

```json
{
  "question": "Como solicitar acesso ao ambiente de testes?"
}
```

## Python - RAG

- POST /internal/rag/ingest
- POST /internal/rag/query

Responsável: Walquiria.

Contratos oficiais do serviço:

- [RAG API](https://gitlab.com/devs2blu-hackathon-grupo-02/rag-service/-/blob/hml/contracts/RAG_API.md)
- [OpenAPI JSON](https://gitlab.com/devs2blu-hackathon-grupo-02/rag-service/-/blob/hml/contracts/openapi.json)

Os contratos do RAG estão versionados na branch hml.

## Padrões compartilhados

- REST e JSON UTF-8.
- Identificadores UUID.
- Datas ISO 8601.
- Autenticação JWT.
- Autenticação adicional entre serviços internos.
- GET /health e GET /ready em cada backend.
- Flutter não acessa diretamente o banco ou RAG.
- Credenciais fora do Git.
- Somente dados fictícios.

## Status de resposta do Oráculo

- answered
- conflict
- insufficient_evidence

## Pendências de integração

- Java: publicar OpenAPI de autenticação e fontes.
- C#: publicar OpenAPI da API de chat.
- Flutter: consumir os contratos públicos.
- RAG: implementação concluída e testada com dependências simuladas; validar integração real com Java, C# e S3.
- Plataforma: integrar serviços em Kubernetes.

Os endpoints RAG estão implementados, mas permanecem
desabilitados por padrão até a validação integrada.

- RAG_QUERY_ENABLED=false
- RAG_INGEST_ENABLED=false


## Comunicação interna entre serviços

| Origem | Destino | Variável de ambiente |
|---|---|---|
| Java | Python RAG | JAVA_RAG_TOKEN |
| Python RAG | Java | RAG_JAVA_TOKEN |
| C# | Python RAG | CSHARP_RAG_TOKEN |

Os tokens internos devem ser enviados pelo header
X-Service-Token, com os valores configurados
nos respectivos serviços.

Nas consultas realizadas pelo usuário, encaminhar
também o JWT pelo header Authorization: Bearer.

Os valores dos tokens não devem constar neste
documento nem no Git.

## Metadados para ingestão

Contrato proposto para validação com o Java:

GET /internal/sources/{source_id}/versions/{source_version_id}

Campos esperados:

- source_id
- source_version_id
- object_key
- content_hash
- media_type

O Python recupera o documento do S3, valida
a integridade SHA-256 e realiza a indexação.

O Java somente deve ativar a nova versão
após confirmação de ingestão bem-sucedida.

## Provedores de inteligência artificial

Ollama:
- BGE-M3.
- Qwen 2.5 3B.
- Validado com modelos reais localmente.

Amazon Bedrock:
- Titan Text Embeddings V2.
- Amazon Nova Lite.
- Testado com mocks.
- Validação real pendente de autorização.

Não misturar embeddings de modelos diferentes.
