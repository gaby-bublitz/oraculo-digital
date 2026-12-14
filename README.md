# Oráculo Digital — 1º Lugar no 6º Hackathon +Devs2Blu (Desafio Nuvme)

Sistema corporativo de **gestão de conhecimento institucional e consulta inteligente com RAG (Retrieval-Augmented Generation)** e controle de acesso baseado em papéis e departamentos (**RBAC / ACL**).

> **Conquista:** Projeto vencedor em **1º lugar** dentre todas as equipes participantes do 6º Hackathon +Devs2Blu (Grupo 02 — Deployers).

---

## Arquitetura do Ecossistema

O projeto é estruturado em microsserviços especializados com isolamento de responsabilidades e schemas dedicados no PostgreSQL 16 (`pgvector`):

| Módulo | Tecnologia | Porta Local | Responsabilidade |
| :--- | :--- | :---: | :--- |
| **`frontend-flutter`** | Flutter Web + Nginx | `3000` | Interface web responsiva para autenticação, cadastro de fontes e chat com citações |
| **`backend-java`** | Java 21 + Spring Boot + Flyway | `8080` | Identidade, autenticação JWT, RBAC/departamentos (`auth`), ingestão de fontes (`knowledge`) e autorização interna |
| **`backend-csharp`** | .NET 10 (ASP.NET Core) | `8081` | API de chat autenticada, validação de JWT e orquestração das perguntas ao serviço RAG |
| **`rag-service`** | Python 3.12 + FastAPI + Alembic | `8000` | Chunking, geração de embeddings (`bge-m3`), busca vetorial (`pgvector`) e resposta fundamentada (`qwen2.5`) |
| **`devops-infra`** | Docker, Kubernetes (K3s), Terraform, Ansible | — | Provisionamento da infraestrutura AWS, scripts SQL de inicialização, TLS e pipelines CI/CD |
| **`docs`** | Markdown / OpenAPI | — | Contratos de API, arquitetura, requisitos e critérios de aceite |

---

## Como Executar Tudo Localmente com Docker Compose

### Pré-requisitos
- Docker e Docker Compose v2+
- ~8 GB de RAM livres (para os modelos locais do Ollama `bge-m3:567m` e `qwen2.5:3b`)

### Passo a passo

1. **Configure as variáveis de ambiente:**
   cp .env.example .env

2. **Suba todos os serviços e dependências (PostgreSQL + pgvector, MinIO, Ollama, Java, C#, Python e Flutter):**
   docker compose up --build -d

   *(Na primeira execução, o container `ollama-pull` baixará automaticamente os modelos `bge-m3:567m` e `qwen2.5:3b`).*

3. **Acesse a aplicação e as documentações interativas:**
   - **Aplicação Web (Flutter):** `http://localhost:3000`
   - **Swagger Backend Java (Auth & Knowledge):** `http://localhost:8080/swagger-ui.html`
   - **Swagger Backend C# (Chat):** `http://localhost:8081/swagger`
   - **Docs FastAPI (RAG):** `http://localhost:8000/docs`
   - **Console MinIO (S3 local):** `http://localhost:9001` (`minioadmin` / `minioadmin123`)

### Contas de Demonstração Provisionadas Automaticamente

| Perfil | E-mail | Senha | Departamento |
| :--- | :--- | :--- | :--- |
| **Administrador** | `admin@oraculodigital.local` | `DemoOraculo@2026` | Todos |
| **Colaborador (Operações)** | `operacoes@oraculodigital.local` | `DemoOraculo@2026` | `Operacoes` |
| **Colaborador (Suporte)** | `suporte@oraculodigital.local` | `DemoOraculo@2026` | `Suporte` |
