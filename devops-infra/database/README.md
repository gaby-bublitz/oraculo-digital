# Oráculo Digital - PostgreSQL Local

## Pré-requisitos

- Docker
- Docker Compose
- OpenSSL
- Git
- Bash

## Inicialização

Na raiz do repositório devops-infra:

```bash
cd database
./setup-local.sh
```

O script gera credenciais individuais no arquivo .env
e inicializa o PostgreSQL com pgvector.

## Configuração

- Host: localhost
- Porta: 5432
- Database: oraculo_digital
- PostgreSQL: 16
- Container: oraculo-postgres

## Credenciais por domínio

| Responsavel | Usuario | Schema | Variavel de senha |
|-------------|---------|--------|-------------------|
| Gaby | app_auth | auth | APP_AUTH_PASSWORD |
| Vini | app_knowledge | knowledge | APP_KNOWLEDGE_PASSWORD |
| Walquiria | app_rag | rag | APP_RAG_PASSWORD |
| Pedro | app_chat | chat | APP_CHAT_PASSWORD |

As senhas são geradas localmente no arquivo .env.

## Java

JDBC URL:

jdbc:postgresql://localhost:5432/oraculo_digital

Os módulos auth e knowledge devem utilizar as
credenciais dos respectivos schemas.

## C# / .NET

Host=localhost;Port=5432;Database=oraculo_digital;Username=app_chat;Password=LOCAL_PASSWORD

## Python

postgresql+psycopg://app_rag:LOCAL_PASSWORD@localhost:5432/oraculo_digital

Substituir LOCAL_PASSWORD pela senha local correspondente.

## Operação

```bash
docker compose ps
docker compose logs postgres
docker compose stop
docker compose start
```

Não executar docker compose down -v, pois remove
o volume persistente e os dados do banco.

## Segurança

- Não versionar o arquivo .env.
- Não compartilhar senhas no GitLab.
- Cada usuário possui seu próprio schema.
- Flutter consome somente as APIs.
- Migrations pertencem aos serviços responsáveis.
- Scripts init são executados na criação inicial do volume.
- O banco local não depende da AWS.
