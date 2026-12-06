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
