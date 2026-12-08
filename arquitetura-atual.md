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
- EC2 t3.large: 2 vCPUs e 8 GB de RAM.
- Ampliação autorizada pelo professor.
- Infraestrutura gerenciada por Terraform.
- Terraform State remoto no S3.
- Kubernetes K3s instalado com Ansible.
- Namespace oraculo-dev.
- PostgreSQL 16 com extensão pgvector.
- PostgreSQL com PVC de 10 GiB.
- Ollama com PVC de 15 GiB.
- Serviços internos do tipo ClusterIP.
- Acesso administrativo por AWS Session Manager.
- Banco sem exposição pública direta.
- S3 Knowledge privado, criptografado e versionado.
- Backup PostgreSQL com integridade SHA-256 validada.

A infraestrutura foi validada antes do bloqueio
de acesso à AWS ocorrido em 08/12/2026.
A disponibilidade atual precisa ser reconfirmada.

## Banco de dados

- auth: autenticação e autorização.
- knowledge: fontes, versões e permissões.
- rag: embeddings e registros de ingestão.
- chat: histórico de conversas, se implementado.

Desenvolvimento local disponível via Docker Compose.

## Inteligência artificial

Provedor padrão selecionado: Ollama.

- BGE-M3: embeddings de 1024 dimensões.
- Qwen 2.5 3B: geração de respostas.
- Ollama implantado no Kubernetes K3s.
- Modelos armazenados em volume persistente.
- Carregamento de um modelo por vez.
- Limite de memória do Ollama: 4 GiB.

### Evidências de inferência na AWS

- BGE-M3: embedding válido em aproximadamente 4,52 segundos.
- Qwen 2.5: resposta estruturada em aproximadamente 20,2 segundos.
- Nenhum reinício do pod observado durante a validação.
- Consumo simultâneo de todos os serviços ainda não validado.

### Provedor alternativo

- Amazon Bedrock.
- Titan Text Embeddings V2.
- Amazon Nova Lite.
- Implementação e testes com mocks concluídos.
- Inferência real bloqueada por restrição IAM.
- Alternativa disponível mediante autorização institucional.

Embeddings de modelos diferentes não devem ser
misturados. A troca de modelo exige reindexação.

## Segurança

- Autenticação JWT prevista na integração Java.
- Autenticação interna entre serviços.
- Filtragem de fontes e versões autorizadas.
- Validação SHA-256 dos documentos.
- Credenciais externas ao Git.
- Endpoints RAG desabilitados por padrão até
  validação do ambiente integrado.

## Situação da integração

### Validado anteriormente na AWS

- Infraestrutura Terraform e Kubernetes K3s.
- PostgreSQL 16 e pgvector.
- Armazenamento S3.
- Ollama e inferência real dos dois modelos.

### Concluído localmente e versionado

- Motor Python RAG.
- Recuperação semântica com evidências autorizadas.
- Respostas estruturadas e tratamento de conflitos.
- Integração de consulta e ingestão preparada.
- 75 testes automatizados aprovados.
- CI/CD GitLab com relatório JUnit.
- Build Docker e smoke test local.
- Manifesto Kubernetes do RAG.
- Scripts de Secrets, exportação e deployment.
- Imagem compactada de aproximadamente 96 MB.
- Integridade SHA-256 da imagem validada.

### Pendências

- Restabelecer acesso autorizado à AWS.
- Confirmar disponibilidade da infraestrutura existente.
- Conferir configuração Terraform do tipo da EC2.
- Transferir a imagem Docker para a EC2.
- Configurar Secrets reais.
- Validar scripts no Kubernetes.
- Implantar o Python RAG.
- Validar health, readiness e integração real.
- Integrar Java, C#, Flutter e S3.
- Validar capacidade com todos os serviços ativos.

Consulta e ingestão permanecem desabilitadas
até a validação integrada e configuração dos tokens.

## Rastreabilidade

| Repositório | Merge na hml | Entrega |
|---|---|---|
| devops-infra | a8eb15b | Infraestrutura compartilhada |
| devops-infra | cb0e2ab | Ollama no K3s |
| devops-infra | 0b9d1bf | Manifesto do RAG |
| devops-infra | e0398be | Scripts de deployment |
| rag-service | 97d0675 | Motor RAG |
| rag-service | a289dd6 | Integração segura |
| rag-service | f8c4826 | Bedrock e provedores |
| rag-service | 74531c9 | CI/CD e testes |
| backend-java | 2513baa | Estrutura Java revisada |
| docs | 8b1a92b | Requisitos e contratos |

A imagem Docker preparada para implantação corresponde
ao commit f8c4826. O merge posterior 74531c9
alterou somente testes e pipeline.
