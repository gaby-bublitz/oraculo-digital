# Oráculo Digital - RAG Service

Equipe: Deployers - Grupo 02
Responsável: Walquiria Avelar

## Tecnologias

- Python 3.12
- FastAPI
- SQLAlchemy
- Alembic
- PostgreSQL 16
- pgvector
- Docker
- AWS Bedrock e S3 (integração planejada)

## Desenvolvimento local

Pré-requisito: PostgreSQL inicializado pelo
devops-infra/database/setup-local.sh.

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements-lock.txt
cp .env.example .env
```

Configurar DB_PASSWORD com a senha local
do usuário app_rag antes de executar:

```bash
alembic upgrade head
python -m uvicorn app.main:app --port 8000 --reload
```

## Endpoints

| Método | Rota | Consumidor |
|--------|------|------------|
| GET | /health | Plataforma |
| GET | /ready | Plataforma |
| POST | /internal/rag/ingest | Java |
| POST | /internal/rag/query | C# |

Swagger: http://localhost:8000/docs

## Contratos

- contracts/RAG_API.md
- contracts/openapi.json

## Testes

```bash
python -m pytest tests/ -v
```

## Docker

```bash
docker build -t oraculo-rag:0.1.0 .
```

## Status

- Fundação PostgreSQL e pgvector implementada.
- Migrations RAG implementadas.
- Health e readiness implementados.
- Contratos de ingestão e consulta disponíveis.
- Endpoints POST provisórios retornam HTTP 503.
- Autorização, ingestão e IA em desenvolvimento.
- Infraestrutura AWS ainda não provisionada.

## Segurança

- Não versionar credenciais.
- Não expor endpoints internos publicamente.
- Validar identidade e permissões antes da busca.
- Utilizar exclusivamente dados fictícios.

## Integracao entre servicos

Endpoints internos:

- POST /internal/rag/query
- POST /internal/rag/ingest

Variaveis de ambiente:

| Variavel | Finalidade |
|---|---|
| RAG_QUERY_ENABLED | Habilitar consulta |
| RAG_INGEST_ENABLED | Habilitar ingestao |
| JAVA_BASE_URL | URL interna do Java |
| CSHARP_RAG_TOKEN | Autenticacao C# para RAG |
| JAVA_RAG_TOKEN | Autenticacao Java para RAG |
| RAG_JAVA_TOKEN | Autenticacao RAG para Java |
| AWS_REGION | Regiao AWS |
| S3_BUCKET_NAME | Bucket de conhecimento |

As rotas permanecem desabilitadas por padrao.

Credenciais reais devem ser injetadas pelo ambiente
ou Kubernetes Secrets, nunca versionadas.

## Validacoes - 08/12/2026

- 66 testes automatizados aprovados.
- 4 cenarios de seguranca validados na AWS.
- 4 cenarios de resposta com IA real aprovados.
- Ingestao e reprocessamento sem duplicidade.
- Integracao dos endpoints validada com mocks.
- Verificacao de integridade SHA-256.

## Pendencias de integracao

- Validacao real do JWT pela API Java.
- Permissoes IAM especificas das aplicacoes.
- Integracao real Java, C# e Python.
- Disponibilizacao compartilhada dos modelos de IA.
- Tratamento e testes adicionais de documentos malformados.
