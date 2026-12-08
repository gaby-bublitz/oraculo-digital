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
