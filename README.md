# backend-java

Repositório do backend Java do Grupo 02 (Hackathon SENAC).

## Objetivo

Serviço de backend em Spring Boot. O problema de negócio ainda não foi apresentado: este repositório ainda não contém entidades, contratos de API ou regras de negócio — apenas a estrutura de preparação (pipeline de CI/CD e documentação).

## Equipe responsável

Gabrielly Francini Bublitz, Vinicius Siqueira.

## Stack prevista

Spring Boot / JDK — versão LTS a definir com a equipe (sem CVEs conhecidas) assim que o desafio for conhecido. Ver [checklist de decisões](https://gitlab.com/devs2blu-hackathon-grupo-02/docs/-/blob/hml/checklist-decisoes-desafio.md).

## Clonar o repositório

```bash
git clone git@gitlab.com:devs2blu-hackathon-grupo-02/backend-java.git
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

O `.gitlab-ci.yml` já inclui os templates reutilizáveis de [devops-infra/gitlab-ci/templates/](https://gitlab.com/devs2blu-hackathon-grupo-02/devops-infra/-/tree/hml/gitlab-ci/templates) (`stages`, `security`, `merge-gate`, `deploy`, `java`), mas a pipeline está **intencionalmente bloqueada** (`workflow: rules: when: never`) enquanto não há código de aplicação real — isso evita execuções sobre um repositório vazio.

Para reativar a pipeline quando o código real existir: remover o bloco `workflow` no topo do `.gitlab-ci.yml`. Os templates incluídos já estão prontos e não exigem nenhuma outra mudança.

**Importante:** enquanto a pipeline está bloqueada (nenhum pipeline chega a ser criado), a exigência "Pipelines must succeed before merging can happen" está **desligada** nas configurações do projeto (Settings > Merge requests > Merge checks) — exceção temporária, só para este período sem código de aplicação, para não travar todo Merge Request por falta de pipeline. Ao reativar a pipeline acima, é **obrigatório** também marcar de novo essa opção em Settings > Merge requests > Merge checks, restaurando o Merge Gate obrigatório.

## Status atual

Aguardando a apresentação oficial do desafio. Nenhuma decisão de negócio, versão de dependência ou contrato de API deve ser antecipada — ver [checklist de decisões](https://gitlab.com/devs2blu-hackathon-grupo-02/docs/-/blob/hml/checklist-decisoes-desafio.md).

# Oráculo Digital - JAVA + SpringBoot (Grupo 02)

Serviço backend em **Java 21 + Spring Boot 4.2.0** (`com.devs2blu.backend_java`) responsável pela gestão de identidade, autenticação (JWT), controle de acesso (RBAC) e cadastro/armazenamento de fontes de conhecimento do **Oráculo Digital**.

## Dependências e Stack
- **Java 21 (LTS)** & **Spring Boot 4.2.0** (`spring-boot-starter-webmvc`, `validation`, `security`, `data-jpa`, `flyway`, `actuator`)
- **JWT:** `io.jsonwebtoken:jjwt` (`0.12.6`)
- **Armazenamento de Objetos:** AWS SDK for Java v2 (`software.amazon.awssdk:s3` — BOM `2.29.52`)
- **Banco de Dados:** PostgreSQL 16 + Flyway (`flyway-database-postgresql`)
- **Documentação OpenAPI / Swagger:** `springdoc-openapi-starter-webmvc-ui` (`3.2.1`)
- **Observabilidade:** Micrometer + Prometheus (`micrometer-registry-prometheus`)
- **Produtividade & Testes:** Lombok, Spring Boot DevTools, JUnit 5, Mockito, Spring Security Test

## Porta e Documentação
- **Porta HTTP padrão:** `8080`
- **Swagger UI:** `http://localhost:8080/swagger-ui.html`
- **Especificação OpenAPI (JSON):** `http://localhost:8080/v3/api-docs`

## Variáveis de Ambiente
Nenhuma credencial real deve ser versionada no Git. Em ambiente local, valores padrão de desenvolvimento são assumidos caso as variáveis não sejam exportadas:

| Variável | Descrição | Padrão Local | <br>
<br>
| `SERVER_PORT` | Porta HTTP da aplicação | `8080` | <br>
| `DB_HOST` | Host do PostgreSQL 16 | `localhost` | <br>
| `DB_PORT` | Porta do PostgreSQL | `5432` | <br>
| `DB_NAME` | Nome do banco de dados | `oraculo_digital` | <br>
| `DB_USER` | Usuário do banco | `oraculo_java` | <br>
| `DB_PASSWORD` | Senha do banco de dados | `dev_local_only` | <br> 
| `FLYWAY_ENABLED` | Habilita execução automática das migrations | `true` | <br> 
| `JWT_SECRET` | Chave secreta HMAC-SHA256 (mínimo 32 caracteres) | *(valor local)* | <br>
| `JWT_ISSUER` | Emissor (`iss`) do token JWT | `oraculo-digital-auth` | <br>
| `JWT_AUDIENCE` | Audiência (`aud`) do token JWT | `oraculo-digital-services` | <br>
| `JWT_EXPIRATION_MS` | Tempo de expiração do JWT em milissegundos | `28800000` (8h) | <br>
| `INTERNAL_API_KEY` | Token de autenticação entre serviços internos | `internal-dev-token-local` | <br>
| `AWS_REGION` | Região AWS do bucket S3 | `us-east-1` | <br>
| `S3_BUCKET_NAME` | Nome do bucket S3 privado de fontes | *(a configurar)* | <br>
| `RAG_SERVICE_URL` | URL interna do serviço Python RAG | `http://localhost:8000` | <br>
| `KNOWLEDGE_DB_USER` | Usuário do schema knowledge | `app_knowledge` | <br>
| `KNOWLEDGE_DB_PASSWORD` | Senha do usuário `app_knowledge` (obrigatória) | *(sem padrão)* | <br>
| `AWS_S3_ENDPOINT` | Endpoint S3 alternativo (ex.: MinIO local) | *(vazio)* | <br>
| `RAG_INGESTION_ENABLED` | Liga a chamada `POST /internal/rag/ingest`; desligada, versões ficam `pending` | `false` | <br>
| `UPLOAD_MAX_BYTES` | Tamanho máximo de upload | `10485760` (10 MB) |

## Migrations (Flyway)
As migrations ficam em `src/main/resources/db/migration/` e respeitam o isolamento de schemas do PostgreSQL 16 (sem foreign keys físicas entre domínios):
- **`V1__init_auth_schema.sql`** *(Módulo `auth` — Gabrielly)*: Cria o schema `auth` e as tabelas `users`, `departments`, `roles` e `memberships`.
- **Módulo `knowledge` — Vinicius**: migrations em `src/main/resources/db/knowledge-migration/` (pasta separada de `db/migration`, para o Flyway do auth não lê-las), executadas com o usuário `app_knowledge` e histórico próprio em `knowledge.flyway_schema_history`. `V1__init_knowledge_schema.sql` cria `sources`, `source_versions` e `source_acl` (conforme o dicionário de dados) e concede `SELECT` a `app_auth` (query de fontes autorizadas) e `app_rag`. Se as tabelas já existirem fora do Flyway, use `KNOWLEDGE_FLYWAY_BASELINE_ON_MIGRATE=true`.

## Endpoints Desenvolvidos e Planejados

### Infraestrutura & Observabilidade (Implementados)
- `GET /health` — Verifica se o serviço Java está ativo (`200 OK`).
- `GET /ready` — Verifica conectividade ativa com o PostgreSQL (`200 OK` / `503 Service Unavailable`).
- `GET /actuator/prometheus` — Métricas para scraping do Prometheus.

### Módulo `auth` — Autenticação e Autorização (Gabrielly)
- `POST /api/auth/login` — Autenticação de usuário e emissão de JWT *(em desenvolvimento)*.
- `GET /api/users/me` — Retorna perfil, departamentos e papéis do usuário autenticado *(em desenvolvimento)*.
- `POST /api/users` — Cadastro autorizado de novos usuários *(em desenvolvimento)*.
- `GET /internal/access/sources` — Endpoint interno consultado pelo serviço Python RAG para validar os `source_id` autorizados para a identidade *(em desenvolvimento)*.

### Módulo `knowledge` — Gestão de Fontes (Vinicius)
- `POST /api/sources/upload` — multipart (`file`, `title`, `source_type` document|whatsapp|email, `source_date`, `visibility` internal|restricted, `department_id?`, `acl*` no formato `departmentId:roleId`). Grava o original no S3 privado, cria fonte + versão 1 e solicita ingestão ao RAG. Papéis: ADMIN, TECH_LEAD.
- `GET /api/sources` — Fontes do usuário (qualquer status) e as autorizadas pelo RBAC, com status de indexação; ADMIN vê todas.
- `POST /api/knowledge` — JSON (`title`, `content`, `date?`, `visibility?`, `department_id?`, `acl?`): registra experiência profissional (tipo `experience`). Qualquer usuário autenticado.
- `POST /api/sources/{id}/reindex` e `POST /api/sources/{id}/deactivate` — reenviar a versão mais recente à ingestão; desativar a fonte (ADMIN, TECH_LEAD; dono ou ADMIN).

## Como Executar e Testar Localmente

### 1. Validar compilação e rodar testes unitários (sem precisar do banco)
```bash
./mvnw -B clean test
