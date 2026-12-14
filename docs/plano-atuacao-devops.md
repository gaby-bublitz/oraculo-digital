# Plano de atuação compartilhada — Walquiria e Édina

Walquiria de Avelar Mourão e Édina do Prado têm atribuições idênticas e compartilhadas. Este documento **não** estabelece hierarquia nem divisão fixa de tarefas — serve para coordenar quem está em quê a cada momento, evitando trabalho duplicado ou conflitante.

## Princípios

- Qualquer uma pode atuar em qualquer frente: infraestrutura, segurança, automação, pipelines, integração, observabilidade, deploy, troubleshooting, documentação.
- Antes de iniciar uma frente de trabalho, sinalizar para a outra (ex.: mensagem rápida ou atualização neste arquivo) para evitar sobreposição.
- Decisões que afetam infraestrutura real da AWS, GitLab ou acessos devem ser combinadas entre as duas antes de executadas — mesmo quando uma delas já teria autonomia técnica para fazer sozinha.
- Qualquer uma pode revisar/aprovar Merge Requests da outra.

## Frentes de trabalho (preencher conforme o hackathon avança)

| Frente | Responsável no momento | Status | Observações |
|---|---|---|---|
| Templates Terraform | — | a iniciar | |
| Estrutura Ansible | — | a iniciar | |
| Pipelines GitLab CI | — | a iniciar | |
| Observabilidade (Prometheus/Grafana) | — | a iniciar | |
| Gestão de acessos GitLab | — | contínuo | ambas compartilham |
| Documentação | — | contínuo | ambas compartilham |

Atualizar esta tabela conforme o trabalho é distribuído no dia a dia — não precisa de aprovação externa para isso, é só coordenação interna da dupla.

## Pontos de sincronização sugeridos

- Antes de qualquer `terraform apply`/`destroy` real.
- Antes de qualquer alteração de acesso no GitLab.
- Antes de decisões arquiteturais significativas (ex.: adicionar um banco de dados, mudar topologia de rede).
- Ao final de cada dia do hackathon, breve alinhamento do que foi feito e o que falta.

## Acompanhamento — 08/12/2026

As atividades abaixo registram o andamento das entregas,
sem estabelecer divisão permanente de responsabilidades.

| Frente | Status | Evidência ou observação |
|---|---|---|
| Terraform | Provisionamento realizado | EC2, armazenamento e infraestrutura compartilhada |
| Ansible | Utilizado | Preparação do ambiente Kubernetes |
| Kubernetes K3s | Validado anteriormente | Namespace oraculo-dev |
| PostgreSQL e pgvector | Validado anteriormente | Banco persistente e backup validado |
| Ollama | Validado anteriormente | BGE-M3 e Qwen 2.5 |
| Python RAG | Validado localmente | 75 testes aprovados |
| GitLab CI/CD | Parcialmente integrado | Pipelines de infraestrutura e RAG |
| Manifesto RAG | Integrado na hml | Deployment, ConfigMap e Service |
| Scripts RAG | Integrados na hml | Secrets, exportação e deployment |
| Observabilidade | Pendente | Avaliar necessidade e capacidade |
| Documentação | Contínuo | Arquitetura, contratos e evidências |
| Deployment integrado | Bloqueado | Aguardando regularização da AWS |

### Próximo alinhamento entre Walquiria e Édina

- Confirmar regularização das permissões AWS.
- Conferir disponibilidade dos recursos provisionados.
- Validar o estado Terraform e o tipo da EC2.
- Definir meio autorizado para transferência da imagem.
- Revisar Secrets e comunicação entre aplicações.
- Validar recursos disponíveis antes de novos deployments.
- Executar testes integrados e registrar evidências.
- Avaliar observabilidade sem comprometer o MVP.
- Manter controle de custos da infraestrutura compartilhada.

Nenhuma atividade acima altera os princípios de atuação
compartilhada estabelecidos neste documento.
