# Matriz de Rastreabilidade — Oráculo Digital

Data: 08/12/2026
Status: proposta para validação coletiva.

| Requisitos | Evidência | Situação |
|---|---|---|
| RF01-RF02 | Backend Java | Em desenvolvimento |
| RF03-RF04 | S3 Knowledge | Integração pendente |
| RF05 | Filtro de fontes autorizadas | Parcialmente validado |
| RF06-RF07 | Extração e embeddings | Validado no RAG |
| RF08 | Testes de segurança PostgreSQL AWS | Validado anteriormente; integração pendente |
| RF09-RF11 | Cenários de resposta com Ollama | Validado isoladamente |
| RF12 | C# e Flutter | Em desenvolvimento |
| RF13 | Reprocessamento sem duplicidade | Validado |
| RF14 | Histórico de conversas | Opcional |
| RNF01 | JWT Java | Pendente |
| RNF02 | Tokens internos | Testado com mocks |
| RNF03 | Isolamento de schemas | IAM pendente |
| RNF04 | Variáveis de ambiente | Parcialmente validado |
| RNF05 | S3 privado e criptografado | Validado |
| RNF06 | Contratos REST/OpenAPI | Documentado |
| RNF07-RNF08 | Terraform, Ansible e K3s | Implementado |
| RNF09 | 75 testes automatizados | Validado no RAG |
| RNF10 | Health, readiness e probes | Testado localmente; deploy pendente |
| RNF11 | Restrições SCP | Em acompanhamento |
| RNF12 | Dados fictícios | Validado nos testes |
| RNF13 | Autorização indisponível | Testado |
| RNF14 | Factory Ollama/Bedrock | Ollama real e Bedrock com mocks |
| RNF15 | Fontes e versões | Validado no RAG |
| RNF16-RNF17 | Segurança da comunicação | Validação parcial |
| RNF18 | PostgreSQL local | Validado pela equipe |
| RNF19-RNF20 | Observabilidade e desempenho | Inferência medida; carga integrada pendente |

## Evidências versionadas

- Infraestrutura AWS:
  https://gitlab.com/devs2blu-hackathon-grupo-02/devops-infra/-/merge_requests/3

- Motor RAG:
  https://gitlab.com/devs2blu-hackathon-grupo-02/rag-service/-/merge_requests/2

- Integração segura RAG:
  https://gitlab.com/devs2blu-hackathon-grupo-02/rag-service/-/merge_requests/4

- Preparação Bedrock:
  https://gitlab.com/devs2blu-hackathon-grupo-02/rag-service/-/merge_requests/6

- Code Review Java:
  https://gitlab.com/devs2blu-hackathon-grupo-02/backend-java/-/merge_requests/2

## Resultados técnicos

- 75 testes automatizados aprovados.
- Zero falhas na última execução local.
- Quatro cenários de segurança aprovados na AWS.
- Quatro cenários de resposta aprovados com Ollama.
- Sete testes específicos do Bedrock com mocks.
- S3 validado com upload, download e SHA-256.
- Terraform validado anteriormente; reconciliação atual pendente.

## Pendências

- Validação coletiva dos requisitos e regras de negócio.
- Integração real entre Java, C# e Python.
- Deployment completo das aplicações.
- Validação real do Amazon Bedrock, se autorizado e necessário.

## Rastreabilidade das regras de negócio

| Regra | Requisitos relacionados | Situação |
|---|---|---|
| RN01 | RF01, RNF01 | JWT real pendente |
| RN02 | RF02, RF05 | Integração Java pendente |
| RN03 | RF05, RF08 | Filtro vetorial validado |
| RN04 | RF04, RF08 | Filtro de versões validado |
| RN05 | RF04, RF07 | Integração Java pendente |
| RN06 | RF13 | Reprocessamento validado |
| RN07 | RF09, RNF15 | Validado com Ollama |
| RN08 | RF10 | Validado com Ollama |
| RN09 | RF10 | Validação parcial |
| RN10 | RF11 | Validado com Ollama |
| RN11 | RNF01 | Integração JWT pendente |
| RN12 | RNF13 | Testes aprovados |
| RN13 | RNF02, RNF03 | Arquitetura proposta |
| RN14 | RF07, RNF14 | Filtro por modelo implementado |
| RN15 | RF06, RNF15 | Testes simulados aprovados |
| RN16 | RF14 | Escopo opcional |
| RN17 | RF09, RNF17 | Proteção implementada; validar ataques |
| RN18 | RF05, RF08 | Filtro validado; integração pendente |

A aprovação definitiva depende da validação
coletiva e dos testes integrados do MVP.

## Requisitos específicos do desafio Nuvme

| Requisito | Critério de aceite | Situação |
|---|---|---|
| RF15 | Responder perguntas com evidências de WhatsApp e e-mails fictícios | Integração pendente |
| RF16 | Registrar uma experiência profissional e recuperá-la por pergunta | Integração pendente |

## Evidências complementares — 08/12/2026

| Evidência | Repositório | Commit de merge |
|---|---|---|
| Ollama no K3s | devops-infra | cb0e2ab |
| Manifesto RAG | devops-infra | 0b9d1bf |
| Scripts de deployment | devops-infra | e0398be |
| CI/CD Python e JUnit | rag-service | 74531c9 |

### Resultados adicionais

- 75 testes Python aprovados localmente.
- Zero falhas e um aviso não bloqueante.
- Tempo de execução: 2,53 segundos.
- Oito testes Java aprovados em revisão local.
- BGE-M3 validado na AWS: 1024 dimensões.
- Inferência BGE-M3: aproximadamente 4,52 segundos.
- Inferência Qwen: aproximadamente 20,2 segundos.
- Build Docker e smoke test aprovados.
- Imagem exportada de aproximadamente 96 MB.
- Integridade SHA-256 validada.

### Impedimentos atuais

- Acesso AWS indisponível.
- Reconfirmação da infraestrutura pendente.
- Deployment real do RAG pendente.
- Configuração dos Secrets pendente.
- Validação funcional dos scripts no K3s pendente.
- Integração ponta a ponta pendente.

Os resultados AWS correspondem às validações
anteriores ao bloqueio de acesso.

Os testes isolados não substituem os critérios
de aceite integrados do MVP.
