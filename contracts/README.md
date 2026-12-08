# Oráculo Digital - Contratos de Integração

Equipe: Deployers - Grupo 02
Versão: 1.0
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

Os links estarão disponíveis após integração
da fundação RAG na branch hml.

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
- RAG: implementar autorização, ingestão e consulta.
- Plataforma: integrar serviços em Kubernetes.

Os endpoints RAG de ingestão e consulta são
provisórios e retornam HTTP 503 até a implementação.
