# backend-csharp — API de chat do Oráculo Digital

Repositório do backend C# do Grupo 02 (Hackathon SENAC).

## O que o serviço faz

É a **API de chat** do Oráculo Digital: recebe as perguntas do app Flutter, valida o
JWT emitido pelo backend Java (serviço de autenticação), encaminha a pergunta ao
serviço **Python RAG** e devolve a resposta ao app.

## Equipe responsável

Pedro Henrique Demmer.

## Requisitos

- [.NET SDK 10](https://dotnet.microsoft.com/download/dotnet/10.0) (`net10.0`). O
  `global.json` fixa o SDK 10.0.x, mesmo que haja SDKs mais novos instalados.
- Docker (opcional, para gerar a imagem).

## Estrutura

```
backend-csharp.slnx              solução (restore/test/publish a partir da raiz)
global.json                      fixa o SDK .NET 10
src/OraculoChat.Api/             ASP.NET Core Minimal API
  Auth/                          validação do JWT (JwtBearer)
  Configuration/                 leitura e validação das variáveis de ambiente
  Endpoints/                     health checks e /api/chat
  Rag/                           cliente HTTP e contrato do serviço Python RAG
  OpenApi/                       esquema Bearer e exemplos no documento OpenAPI
tests/OraculoChat.Api.Tests/     testes de integração (xUnit + WebApplicationFactory)
Dockerfile                       build multi-stage, runtime não-root na porta 8081
```

## Variáveis de ambiente

Toda a configuração vem de variáveis de ambiente / `IConfiguration`. **Nenhum segredo
fica em `appsettings*.json` nem no Git** (a pipeline roda TruffleHog).

| Variável              | Obrigatória | Padrão                       | Descrição |
|-----------------------|-------------|------------------------------|-----------|
| `JWT_SECRET`          | sim         | —                            | Mesma chave HMAC usada pelo backend Java para assinar o JWT. Mínimo de 32 bytes em UTF-8. A aplicação **não sobe** sem ela. |
| `JWT_ISSUER`          | não         | `oraculo-digital-auth`       | `iss` esperado no token. |
| `JWT_AUDIENCE`        | não         | `oraculo-digital-services`   | `aud` esperado no token. |
| `RAG_BASE_URL`        | não         | `http://localhost:8000`      | URL http(s) do Python RAG. |
| `CSHARP_RAG_TOKEN`    | sim         | —                            | Enviado ao RAG no header `X-Service-Token`; deve ser igual à `CSHARP_RAG_TOKEN` do RAG. A aplicação **não sobe** sem ela. |
| `RAG_TIMEOUT_SECONDS` | não         | `90`                         | Timeout da consulta ao RAG (estourou → 504). |
| `ASPNETCORE_HTTP_PORTS` | não       | `8081` (Docker)              | Porta HTTP. |

Sobre o JWT: a jjwt (Java) usa `JWT_SECRET.getBytes(UTF_8)` como chave e escolhe
HS256, HS384 ou HS512 pelo tamanho dela. Por isso a API aceita os três algoritmos
HMAC. São validados assinatura, `iss`, `aud` e expiração (tolerância de 30 s).

## Como rodar localmente

Os segredos locais ficam no `dotnet user-secrets` (fora do repositório). Use o
**mesmo** `JWT_SECRET` configurado no backend Java local:

```bash
cd src/OraculoChat.Api
dotnet user-secrets set JWT_SECRET "<mesma-chave-do-backend-java>"
dotnet user-secrets set CSHARP_RAG_TOKEN "<mesmo-valor-configurado-no-rag>"
dotnet run
```

A API sobe em `http://localhost:8081` (perfil `http` do `launchSettings.json`, ambiente
Development, que é onde o user-secrets é carregado). Também dá para passar as variáveis
direto pelo ambiente, sem user-secrets.

O RAG precisa estar rodando em `RAG_BASE_URL` com `RAG_QUERY_ENABLED=true` e a mesma
`CSHARP_RAG_TOKEN`. Sem o RAG, `/ready` responde 503 e o ask responde 503.

- Documento OpenAPI: `http://localhost:8081/openapi/v1.json`
- Swagger UI: `http://localhost:8081/swagger`. Para testar `POST /api/chat/ask`:
  1. clique em **Authorize** (cadeado, no topo), cole o JWT **sem** o prefixo `Bearer `
     e clique em **Authorize** → **Close**;
  2. abra `POST /api/chat/ask` → **Try it out**, ajuste a pergunta e clique em **Execute**.
  O token fica salvo no navegador até você clicar em **Logout** no mesmo botão.

### Testando com curl

```bash
curl -i http://localhost:8081/health

# Sem token → 401 (ProblemDetails)
curl -i -X POST http://localhost:8081/api/chat/ask \
  -H "Content-Type: application/json" -d '{"question":"Qual é a política de férias?"}'

# Com token válido (obtido no login do backend Java) → resposta do RAG
TOKEN="<jwt>"
curl -i -X POST http://localhost:8081/api/chat/ask \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" -d '{"question":"Qual é a política de férias?"}'
```

## Como rodar os testes

A partir da raiz do repositório:

```bash
dotnet test
# como a pipeline faz (gera JUnit XML):
dotnet test --logger "junit;LogFilePath=test-results/{assembly}.xml"
```

Os testes geram os próprios tokens com segredos fictícios definidos apenas no projeto
de testes, e rodam no ambiente `Testing` (não leem os seus user-secrets).

## Imagem Docker

```bash
docker build -t oraculo-chat-api .
docker run --rm -p 8081:8081 --read-only \
  -e JWT_SECRET="<chave>" -e CSHARP_RAG_TOKEN="<token>" \
  -e RAG_BASE_URL="http://host.docker.internal:8000" oraculo-chat-api
```

- Build com `mcr.microsoft.com/dotnet/sdk:10.0` e runtime `mcr.microsoft.com/dotnet/aspnet:10.0`.
- Roda como usuário **não-root** (`USER $APP_UID`) e funciona com `readOnlyRootFilesystem: true`.
- Escuta na porta **8081** (`ASPNETCORE_HTTP_PORTS=8081`).
- Segredos são injetados em tempo de execução (Secret do Kubernetes), nunca na imagem.

## Endpoints atuais

| Método | Rota                              | Auth | Resposta |
|--------|-----------------------------------|------|----------|
| GET    | `/health`, `/health/live`         | não  | 200 `{"status":"UP"}` |
| GET    | `/ready`, `/health/ready`         | não  | 200 `{"status":"UP"}` se o `GET /health` do RAG responder em até 3 s; senão 503. |
| POST   | `/api/chat/ask`                   | JWT  | Corpo `{"question":"..."}` (1 a 4000 caracteres após `trim`). Ver abaixo. |
| GET    | `/openapi/v1.json`, `/swagger`    | não  | Documento OpenAPI e Swagger UI. |

### `POST /api/chat/ask`

A pergunta (já com `trim`) vai para `POST {RAG_BASE_URL}/internal/rag/query` com o
**mesmo JWT** do usuário (`Authorization`) e o header `X-Service-Token`. A resposta 200
é a do RAG, no mesmo formato (`contracts/RAG_API.md` do rag-service):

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

`status` é `answered`, `conflict` ou `insufficient_evidence` (todos 200).

| Situação                                         | Resposta |
|--------------------------------------------------|----------|
| Pergunta inválida                                | 400 (o RAG não é chamado) |
| Token ausente/inválido ou `sub` não-UUID         | 401 |
| RAG responde 403 (sem permissão)                 | 403 |
| RAG fora do ar ou responde 503                   | 503 |
| RAG não responde em `RAG_TIMEOUT_SECONDS`        | 504 |
| Outro status do RAG ou JSON fora do contrato     | 502 |

Todos os erros saem em **ProblemDetails** (`application/problem+json`). O 401 não
revela o motivo técnico da falha (expirado, assinatura, issuer...). Token, header
`Authorization` e conteúdo das perguntas nunca são logados acima de Debug.

## O que falta

- **Histórico**: `GET /api/chat/history` (opcional no contrato).

## Clonar o repositório

```bash
git clone git@gitlab.com:devs2blu-hackathon-grupo-02/backend-csharp.git
```

## Branches e fluxo de Merge Request

`hml` (homologação) e `main` (produção) são as únicas branches permanentes, ambas protegidas — sem push direto, sem force push.

```bash
git checkout hml
git pull
git checkout -b feature/nome-da-mudanca
# ... commits ...
git push -u origin feature/nome-da-mudanca
```

Em seguida, abrir um Merge Request para `hml` na UI do GitLab. Depois de validado em homologação, um segundo MR promove `hml` para `main`. Detalhes completos (tipos de branch, Merge Gate, critérios de aprovação) em [estrategia-git.md](https://gitlab.com/devs2blu-hackathon-grupo-02/docs/-/blob/hml/estrategia-git.md), no repositório `docs`.

## Documentação compartilhada

Arquitetura, onboarding, gestão de acessos e restrições da fase atual ficam no repositório [docs](https://gitlab.com/devs2blu-hackathon-grupo-02/docs).

## Pipeline de CI/CD

O `.gitlab-ci.yml` já inclui os templates reutilizáveis de [devops-infra/gitlab-ci/templates/](https://gitlab.com/devs2blu-hackathon-grupo-02/devops-infra/-/tree/hml/gitlab-ci/templates) (`stages`, `security`, `merge-gate`, `deploy`, `csharp`), mas a pipeline está **intencionalmente bloqueada** (`workflow: rules: when: never`). A reativação fica a cargo do DevOps.

Para reativar a pipeline: remover o bloco `workflow` no topo do `.gitlab-ci.yml`. Os templates incluídos já estão prontos e não exigem nenhuma outra mudança.

**Importante:** enquanto a pipeline está bloqueada (nenhum pipeline chega a ser criado), a exigência "Pipelines must succeed before merging can happen" está **desligada** nas configurações do projeto (Settings > Merge requests > Merge checks) — exceção temporária, para não travar todo Merge Request por falta de pipeline. Ao reativar a pipeline acima, é **obrigatório** também marcar de novo essa opção em Settings > Merge requests > Merge checks, restaurando o Merge Gate obrigatório.
