# Arquitetura Atual — Oráculo Digital

Data: 08/12/2026
Equipe: Deployers — Grupo 02

Este documento atualiza a visão preliminar registrada
em arquitetura.md após a apresentação do desafio.

## Aplicações

| Componente | Tecnologia | Responsável |
|---|---|---|
| Autenticação e autorização | Java / Spring Boot | Gaby |
| Gestão de conhecimento | Java / Spring Boot | Vini |
| Chat | C# / ASP.NET Core | Pedro |
| Interface | Flutter | Manu |
| Motor RAG | Python / FastAPI | Walquiria |
| Banco de dados | PostgreSQL 16 / pgvector | Walquiria |
| Infraestrutura e CI/CD | Terraform / Ansible / K3s | Walquiria e Édina |

## Arquitetura lógica proposta

```mermaid
flowchart TD
    Flutter[Flutter] --> Java[Java - Auth e Knowledge]
    Flutter --> CSharp[C# - Chat]
    CSharp --> RAG[Python - RAG]
    Java --> RAG
    RAG --> Java
    Java --> S3[(S3 Knowledge)]
    RAG --> S3
    Java --> PG[(PostgreSQL)]
    CSharp -. Histórico opcional .-> PG
    RAG --> PG
    RAG --> Provider{Provedor IA}
    Provider --> Ollama[Ollama]
    Provider --> Bedrock[Amazon Bedrock]
```

## Infraestrutura AWS provisionada

- Região us-east-1.
- EC2 t3.small.
- Infraestrutura gerenciada por Terraform.
- Terraform State remoto no S3.
- Kubernetes K3s instalado com Ansible.
- Namespace oraculo-dev.
- PostgreSQL 16 com armazenamento persistente.
- Extensão pgvector.
- Acesso administrativo por AWS Session Manager.
- Banco sem exposição pública direta.
- S3 Knowledge privado, criptografado e versionado.

## Banco de dados

- auth: autenticação e autorização.
- knowledge: fontes, versões e permissões.
- rag: embeddings e registros de ingestão.
- chat: histórico de conversas, se implementado.

Desenvolvimento local disponível via Docker Compose.

## Inteligência artificial

Provedor padrão validado localmente:

- Ollama.
- BGE-M3: embeddings de 1024 dimensões.
- Qwen 2.5 3B: geração de respostas.

Provedor alternativo preparado:

- Amazon Bedrock.
- Titan Text Embeddings V2.
- Amazon Nova Lite.
- Validação simulada concluída.
- Inferência real pendente de autorização.

## Segurança

- Autenticação JWT prevista na integração Java.
- Autenticação interna entre serviços.
- Filtragem de fontes e versões autorizadas.
- Validação SHA-256 dos documentos.
- Credenciais externas ao Git.
- Endpoints RAG desabilitados por padrão até
  validação do ambiente integrado.

## Situação da integração

- Infraestrutura AWS provisionada e validada.
- Motor RAG validado localmente e com PostgreSQL AWS.
- 73 testes automatizados aprovados.
- Integração real com Java e C# pendente.
- Deployment completo no K3s pendente.
- Permissões IAM e capacidade EC2 em avaliação.
