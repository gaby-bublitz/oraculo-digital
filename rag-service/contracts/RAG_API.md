# Oráculo Digital - Contrato RAG API v1

Responsável: Walquiria Avelar
Stack: Python / FastAPI
Porta local: 8000
Status: proposta para integração

## POST /internal/rag/ingest

Consumidor: Java - Vini

Request:

```json
{
  "source_id": "00000000-0000-4000-8000-000000000001",
  "source_version_id": "00000000-0000-4000-8000-000000000002"
}
```

Response (ingestão síncrona concluída):

```json
{
  "source_id": "00000000-0000-4000-8000-000000000001",
  "source_version_id": "00000000-0000-4000-8000-000000000002",
  "status": "completed",
  "chunks_count": 5
}
```

RAG consulta metadados autorizados no Java.
Não aceitar caminho arbitrário de arquivo do cliente.
Reprocessar a mesma versão sem duplicar chunks.
Somente o Java ativa a nova versão após sucesso.

## POST /internal/rag/query

Consumidor: C# - Pedro

Request:

```json
{
  "question": "Como solicitar acesso ao ambiente de testes?"
}
```

Headers:

- Authorization: Bearer JWT_DO_USUARIO
- X-Service-Token: CREDENCIAL_INTERNA

A identidade deve vir do token validado.
Não confiar em user_id, department_id ou role
informados diretamente no corpo da requisição.

Response:

```json
{
  "query_id": "00000000-0000-4000-8000-000000000003",
  "status": "answered",
  "answer": "Abra uma solicitação pelo portal interno.",
  "sources": [
    {
      "source_id": "00000000-0000-4000-8000-000000000001",
      "source_version_id": "00000000-0000-4000-8000-000000000002",
      "type": "document",
      "title": "Manual de acessos",
      "date": "2026-12-01",
      "locator": "p. 2"
    }
  ],
  "divergences": []
}
```

Status de negócio:

- answered
- conflict
- insufficient_evidence

## GET /internal/access/sources

Provedor: Java - Gaby e Vini
Consumidor: Python - RAG

Retornar apenas fontes ativas e suas versões
correntes, autorizadas para a identidade autenticada.

Campos mínimos por fonte:

- source_id
- source_version_id
- type
- title
- date

A busca vetorial deve filtrar os pares autorizados
(source_id, source_version_id) antes da recuperação.

Sem permissão ou com autorização indisponível,
não recuperar conteúdo.

## Health checks

- GET /health
- GET /ready

Consumidor: Edina / Kubernetes

## Erros HTTP

- 400: dados inválidos
- 401: autenticação inválida
- 403: acesso negado
- 422: falha de validação do payload
- 503: dependência indisponível

## Segurança

- Rotas internas não expostas ao Flutter.
- Autenticação entre serviços obrigatória.
- JWT do usuário validado.
- S3 privado.
- Nenhum token ou documento nos logs.
- Dados exclusivamente fictícios.
- Não inventar respostas sem evidências.
- Não revelar a existência de fontes proibidas.

A estratégia de autenticação interna e o endpoint
de metadados para ingestão devem ser fechados com
Gaby, Vini, Pedro e Edina antes da integração real.

## GET /internal/sources/{source_id}/versions/{source_version_id}

Provedor: Java - Vini
Consumidor: Python - RAG
Status: proposta para validacao da equipe

Header obrigatorio:
- X-Service-Token

Campos obrigatorios do retorno:

- source_id: UUID
- source_version_id: UUID
- object_key: string
- content_hash: SHA-256 hexadecimal
- media_type: tipo MIME

Tipos MIME suportados:

- text/plain
- application/pdf
- application/vnd.openxmlformats-officedocument.wordprocessingml.document

Regras:

- Validar autenticacao entre servicos.
- Retornar somente a versao solicitada.
- Permitir indexacao de versoes ainda nao ativadas.
- Utilizar uma chave S3 imutavel por versao.
- Validar SHA-256 antes da indexacao.
- Limitar documentos a 10 MiB.
- Limitar a indexacao a 200 chunks.
- Utilizar embeddings de 1024 dimensoes.
- Nao ativar a versao antes do retorno completed.
- Nao aceitar caminhos arbitrarios enviados pelo usuario.
