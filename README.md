# backend-java

Repositório do backend Java do Grupo 02 — **Deployers (EQ2)** (Hackaton +Devs2Blu 2026 · Desafio 14: *Oráculo Digital* — Nuvme).

## Objetivo

Serviço de backend em **Java 21 + Spring Boot 4.2.0** responsável pela gestão de identidade, autenticação (JWT), controle de acesso por papéis e departamentos (RBAC), autorização interna de fontes para o serviço Python RAG (`/internal/access/sources`) e gestão/armazenamento de fontes de conhecimento (`auth` e `knowledge`).

## Equipe responsável

- **Desenvolvimento Backend (Java):** <br><br>
Gabrielly Francini Bublitz (`auth` / RBAC / segurança), <br>
Vinicius Siqueira (`knowledge` / upload / S3).

## Stack adotada

- **Linguagem e Framework:** Java 21 (LTS) + Spring Boot 4.2.0
- **Banco de Dados e Migrations:** PostgreSQL 16 + Flyway (schemas isolados `auth` e `knowledge`)
- **Segurança & Storage:** Spring Security, JWT (`jjwt 0.12.6`), token interno (`X-Service-Token`) e AWS SDK S3 v2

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

O `.gitlab-ci.yml` utiliza os templates reutilizáveis de [devops-infra/gitlab-ci/templates/](https://gitlab.com/devs2blu-hackathon-grupo-02/devops-infra/-/tree/hml/gitlab-ci/templates) (`stages`, `security`, `merge-gate`, `deploy`, `java`), e já está ativo para validação automática nos Merge Requests.

- **Testes e Build**: Execução da suíte JUnit e empacotamento Maven.
- **Segurança** (`merge_gate`): Varredura de dependências com Trivy FS (gerando relatório JSON com cache Maven para evitar rate limit).
- **Deploy**: Publicação automática EKS/ECR desabilitada; a implantação em homologação é feita de forma controlada no cluster AWS K3s (`oraculo-dev`) após revisão e aprovação do MR.


**Importante:** enquanto a pipeline está bloqueada (nenhum pipeline chega a ser criado), a exigência "Pipelines must succeed before merging can happen" está **desligada** nas configurações do projeto (Settings > Merge requests > Merge checks) — exceção temporária, só para este período sem código de aplicação, para não travar todo Merge Request por falta de pipeline. Ao reativar a pipeline acima, é **obrigatório** também marcar de novo essa opção em Settings > Merge requests > Merge checks, restaurando o Merge Gate obrigatório.

## Status atual

Em integração e validação em homologação (`hml`) - módulos `auth` e `knowledge` implementados, migrations versionadas aplicadas no PostgreSQL 16 e suíte de testes unitários aprovada.

# Documentação Oráculo Digital: Java + SpringBoot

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
| `DB_USER` | Usuário do banco (`auth`) | `app_auth` | <br>
| `DB_PASSWORD` | Senha do banco de dados (obrigatória) | *(sem padrão)* | <br>
| `FLYWAY_ENABLED` | Habilita execução automática das migrations | `true` | <br>
| `JWT_SECRET` | Chave secreta HMAC-SHA256 (mínimo 32 caracteres) | *(sem padrão)* | <br>
| `JWT_ISSUER` | Emissor (`iss`) do token JWT | `oraculo-digital-auth` | <br> 
| `JWT_AUDIENCE` | Audiência (`aud`) do token JWT | `oraculo-digital-services` | <br> 
| `JWT_EXPIRATION_MS` | Tempo de expiração do JWT em milissegundos | `28800000` (8h) | <br>
| `RAG_JAVA_TOKEN` | Token esperado no header `X-Service-Token` para rotas `/internal/**` | *(sem padrão)* | <br>
| `JAVA_RAG_TOKEN` | Token enviado pelo Java ao chamar o serviço Python RAG | *(sem padrão)* | <br>
| `BOOTSTRAP_ADMIN_ENABLED` | Habilita criação idempotente do administrador inicial | `false` | <br>
| `BOOTSTRAP_ADMIN_EMAIL` | E-mail do administrador inicial | `admin@oraculodigital.local` | <br>
| `BOOTSTRAP_ADMIN_PASSWORD` | Senha do administrador inicial | *(sem padrão)* | <br>
| `BOOTSTRAP_DEMO_ENABLED` | Habilita seed idempotente de `Suporte` e contas fictícias da demo | `true` | <br>
| `BOOTSTRAP_DEMO_PASSWORD` | Senha injetada nas contas fictícias de Operações e Suporte | *(vazio)* | <br>
| `AWS_REGION` | Região AWS do bucket S3 | `us-east-1` | <br>
| `S3_BUCKET_NAME` | Nome do bucket S3 privado de fontes | *(a configurar)* | <br> 
| `RAG_SERVICE_URL` | URL interna do serviço Python RAG | `http://localhost:8000` | <br>
| `KNOWLEDGE_DB_USER` | Usuário do schema `knowledge` | `app_knowledge` | <br>
| `KNOWLEDGE_DB_PASSWORD` | Senha do usuário `app_knowledge` (obrigatória) | *(sem padrão)* | <br>
| `AWS_S3_ENDPOINT` | Endpoint S3 alternativo (ex.: MinIO local) | *(vazio)* | <br>
| `RAG_INGESTION_ENABLED` | Liga a chamada `POST /internal/rag/ingest`; desligada, versões ficam `pending` | `false` | <br>
| `UPLOAD_MAX_BYTES` | Tamanho máximo de upload | `10485760` (10 MB) | <br>

## Migrations (Flyway)

As migrations respeitam o isolamento de schemas do PostgreSQL 16 (sem foreign keys físicas entre domínios):

**Módulo `auth` — Gabrielly (`src/main/resources/db/migration/`):**

- `V1__init_auth_schema.sql`: Cria o schema `auth` e as tabelas `users`, `departments`, `roles` e `memberships` (com índices e constraint única por usuário/departamento/papel).
- `V2__seed_auth_roles_departments.sql`: Popula os papéis base (`ADMIN`, `TECH_LEAD`, `COLABORADOR`) e departamentos iniciais (`Engenharia`, `Produto`, `Operacoes`).

**Módulo `knowledge` — Vinicius (`src/main/resources/db/knowledge-migration/`):**

- `V1__init_knowledge_schema.sql`: Cria o schema `knowledge` e as tabelas `sources`, `source_versions` e `source_acl` (com histórico próprio em `knowledge.flyway_schema_history`, executado com `app_knowledge`) e concede `SELECT` a `app_auth`.
- `V2__add_media_type.sql`: Adiciona e preenche a coluna obrigatória `media_type` em `knowledge.source_versions`.
- `V3__restrict_rag_access.sql`: Revoga o acesso direto de leitura do papel `app_rag` ao schema `knowledge`, garantindo que toda verificação de permissão passe pelo backend Java.

## Endpoints Implementados

### Infraestrutura & Observabilidade
- `GET /health` — Verifica se o serviço Java está ativo (`200 OK`). <br>
- `GET /ready` — Verifica conectividade ativa com o PostgreSQL (`200 OK` / `503 Service Unavailable`). <br>
- `GET /actuator/prometheus` — Métricas para scraping do Prometheus. <br>

### Módulo `auth` — Autenticação, RBAC e Autorização Interna (Gabrielly)
- `POST /api/auth/login` — Autentica usuário ativo (`email` + `password`) e emite JWT contendo `sub`, `iss`, `aud`, `roles` e `departments`. <br>
- `GET /api/users/me` — Retorna perfil, departamentos e papéis ativos do usuário autenticado via Bearer JWT. <br>
- `POST /api/users` — Cadastro de novos usuários com hash BCrypt e vínculo inicial de departamento/papel (restrito a `ROLE_ADMIN`). <br>
- `GET /api/users` — Listagem de usuários cadastrados e seus vínculos ativos (`ADMIN` ou `TECH_LEAD`). <br>
- `GET /api/departments` e `POST /api/departments` — Listagem e criação de departamentos (`ADMIN` ou `TECH_LEAD`). <br>
- `GET /api/roles` — Listagem dos papéis de acesso disponíveis (`ADMIN` ou `TECH_LEAD`). <br>
- `POST /api/users/{userId}/memberships` e `DELETE /api/users/{userId}/memberships/{membershipId}` — Concessão e revogação de vínculos usuário/departamento/papel (`ADMIN` ou `TECH_LEAD`). <br>
- `GET /internal/access/sources?user_id={uuid}` — Endpoint interno protegido por `X-Service-Token` (`RAG_JAVA_TOKEN`), consultado pelo Python RAG antes da busca vetorial. Retorna a lista autorizada com `source_id`, `source_version_id`, `type`, `title` e `date` (ou `[]` quando não há acesso).

### Módulo `knowledge` — Gestão de Fontes (Vinicius)
- `POST /api/sources/upload` — multipart (`file`, `title`, `source_type` document|whatsapp|email, `source_date`, `visibility` internal|restricted, `department_id?`, `acl*` no formato `departmentId:roleId`). Grava o original no S3 privado, cria fonte + versão 1 e solicita ingestão ao RAG. Papéis: ADMIN, TECH_LEAD.
- `GET /api/sources` — Fontes do usuário (qualquer status) e as autorizadas pelo RBAC, com status de indexação; ADMIN vê todas.
- `POST /api/knowledge` — JSON (`title`, `content`, `date?`, `visibility?`, `department_id?`, `acl?`): registra experiência profissional (tipo `experience`). Qualquer usuário autenticado.
- `POST /api/sources/{id}/reindex` e `POST /api/sources/{id}/deactivate` — reenviar a versão mais recente à ingestão; desativar a fonte (ADMIN, TECH_LEAD; dono ou ADMIN).

## Como Executar e Testar Localmente

### 1. Validar compilação e rodar testes unitários (sem precisar do banco)
```bash
./mvnw -B clean test