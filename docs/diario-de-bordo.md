# Diário de Bordo — Oráculo Digital

Equipe: Deployers — Grupo 02
Projeto: Oráculo Digital
Desafio: Nuvme
Hackathon: SENAC / +Devs2Blu

## Objetivo

Registrar a evolução técnica do projeto, decisões,
validações, impedimentos e evidências de implementação.

## 06/12/2026 — Preparação da equipe

- Organização dos repositórios GitLab.
- Definição da estratégia Git com main e hml.
- Preparação dos templates de infraestrutura.
- Estruturação das roles Ansible.
- Organização das responsabilidades da equipe.
- Definição das regras de segurança e autorização.
- Preparação do ambiente de desenvolvimento.

## 07/12/2026 — Modelagem e preparação

- Levantamento de requisitos do desafio.
- Definição da arquitetura lógica.
- Modelagem do banco de dados.
- Definição dos schemas auth, knowledge, rag e chat.
- Preparação do DER e dicionário de dados.
- Organização dos contratos de integração.
- Preparação do motor de recuperação semântica.

## 08/12/2026 — Infraestrutura AWS

### Atividades

- Provisionamento da infraestrutura compartilhada.
- Configuração do Kubernetes K3s.
- Disponibilização do PostgreSQL 16 e pgvector.
- Configuração de armazenamento persistente.
- Configuração do S3 privado e versionado.
- Validação de acesso administrativo por Session Manager.

### Decisão de capacidade

A EC2 inicialmente utilizava t3.small.

Após avaliação dos recursos necessários para os modelos
de IA, foi autorizada pelo professor a ampliação
para t3.large, com 8 GB de RAM.

Antes da alteração foi realizado backup do PostgreSQL,
com verificação de integridade SHA-256.

A restauração completa do backup ainda não foi testada.

## 08/12/2026 — Inteligência artificial

### Avaliação de provedores

Foram avaliados Ollama e Amazon Bedrock.

O Bedrock foi implementado como provedor alternativo,
com testes simulados aprovados.

A inferência real foi impedida por restrições IAM
para utilização dos modelos.

### Solução adotada

Execução do Ollama na EC2 ampliada.

Modelos:

- BGE-M3: embeddings de 1024 dimensões.
- Qwen 2.5 3B: geração de respostas estruturadas.

### Evidências

| Teste | Resultado |
|---|---|
| Embedding BGE-M3 | Válido |
| Dimensões | 1024 |
| Tempo aproximado | 4,52 segundos |
| Geração Qwen | Resposta estruturada válida |
| Tempo aproximado | 20,2 segundos |
| Reinícios Ollama durante teste | Nenhum observado |

Os testes foram realizados com dados fictícios.

A capacidade simultânea de todos os serviços
ainda precisa ser validada.

## 08/12/2026 — Motor Python RAG

### Implementações

- Extração e fragmentação de documentos.
- Geração de embeddings.
- Recuperação semântica.
- Filtragem por fontes e versões autorizadas.
- Validação de integridade dos documentos.
- Respostas fundamentadas em evidências.
- Tratamento de conflitos e evidências insuficientes.
- Autenticação interna entre serviços.
- Provedores Ollama e Bedrock.
- Endpoints health e readiness.
- Feature flags de consulta e ingestão.

### Testes automatizados

Inicialmente foram aprovados 73 testes.

Durante a preparação da CI/CD foi identificada
uma dependência real do PostgreSQL no teste de readiness.

O teste foi isolado com mocks e foram adicionados
cenários de indisponibilidade do banco e tabela ausente.

Resultado final local:

- 75 testes aprovados.
- Zero falhas.
- Um aviso de depreciação não bloqueante.
- Tempo de execução: 2,53 segundos.
- Relatório JUnit gerado.

## 08/12/2026 — Docker e Kubernetes

- Build Docker concluído.
- Imagem Linux amd64.
- Execução com usuário não-root 10001.
- Smoke test local aprovado.
- Endpoint health retornou UP.
- ConfigMap, Deployment e Service preparados.
- Manifesto integrado na branch hml.

Imagem preparada:

oraculo-rag:f8c4826

Identificador:

sha256:51aea9ca531ce7f8e065389f78ca9208b65664e1188637a618e7a3004f5248df

## 08/12/2026 — Code Review e CI/CD

- Revisão da estrutura inicial Java/Spring Boot.
- Validação independente do build Maven.
- Oito testes Java aprovados localmente.
- Merge da estrutura Java na hml.
- Automação dos testes Python no GitLab.
- Relatório JUnit integrado.
- Merge Request 7 do rag-service concluído.

O CI/CD do Java e das demais aplicações ainda
depende das respectivas configurações e validações.

## 08/12/2026 — Impedimento externo

O acesso à AWS tornou-se indisponível após
as validações realizadas anteriormente.

Erros identificados:

- Explicit Deny.
- InvalidClientTokenId.
- AuthFailure.

A configuração local da AWS CLI foi verificada.

A causa administrativa permanece pendente de confirmação.

Decisão: continuar as atividades locais sem modificar
a infraestrutura existente ou contornar as restrições.

## 08/12/2026 — Preparação do deployment

Scripts integrados ao devops-infra:

- scripts/create-rag-secrets.sh
- scripts/export-rag-image.sh
- scripts/deploy-rag.sh

Validações:

- Sintaxe Bash aprovada.
- Exportação Docker concluída.
- Artefato compactado de aproximadamente 96 MB.
- Checksum SHA-256 validado.
- Arquivos armazenados fora do repositório Git.
- Nenhuma credencial real versionada.

A execução dos scripts de Secrets e deployment
no Kubernetes permanece pendente.

## Evidências Git

| Repositório | Commit | Entrega |
|---|---|---|
| devops-infra | a8eb15b | Infraestrutura |
| devops-infra | cb0e2ab | Ollama |
| devops-infra | 0b9d1bf | Manifesto RAG |
| devops-infra | e0398be | Scripts |
| rag-service | 97d0675 | Motor RAG |
| rag-service | a289dd6 | Integração segura |
| rag-service | f8c4826 | Bedrock |
| rag-service | 74531c9 | CI/CD |
| backend-java | 2513baa | Estrutura inicial |
| docs | 8b1a92b | Requisitos e contratos |

## Próximas atividades

- Regularização do acesso AWS.
- Verificação da infraestrutura existente.
- Transferência segura da imagem Docker.
- Configuração dos Secrets.
- Deployment do Python RAG no K3s.
- Validação real do readiness.
- Testes integrados entre os serviços.
- Validação ponta a ponta do MVP.
- Monitoramento de recursos e custos.
- Alinhamento entre Walquiria e Édina.
