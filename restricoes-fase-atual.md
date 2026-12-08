# Restrições ativas nesta fase

> Atualização de 08/12/2026: As restrições específicas da fase anterior ao desafio devem ser reavaliadas conforme o projeto atual. Permanecem vigentes as exigências de autorização, segurança, isolamento e controle de custos da AWS.

O problema de negócio ainda não foi apresentado. Até lá, valem as restrições abaixo em todos os 5 repositórios do grupo [devs2blu-hackathon-grupo-02](https://gitlab.com/devs2blu-hackathon-grupo-02).

## Em vigor

- Sem implementação de funcionalidades de negócio, entidades ou contratos de API definitivos.
- Sem provisionamento real de infraestrutura AWS (`terraform plan` é ok para validar sintaxe; `apply`/`destroy` não).
- Sem microsserviços, mensageria, API Gateway ou service mesh sem necessidade comprovada pelo desafio.
- Sem instalar ferramentas ou rodar playbooks Ansible que alterem uma máquina, sem autorização explícita.
- A conta AWS é da SENAC, compartilhada entre grupos: nunca presumir permissões/recursos disponíveis, nunca tocar em recursos de outros grupos.
- Sem criar bancos ou buckets antecipadamente.

## O que pode ser feito sem pedir autorização

Leitura/análise de arquivos, criação de templates locais, organização de diretórios, documentação, validação de sintaxe (`terraform validate`, `terraform fmt`, `ansible-lint`, `yamllint`), testes locais não destrutivos, revisão de configs, preparação de scripts e playbooks (sem executá-los).

## O que sempre exige autorização explícita da dupla DevOps (Walquiria de Avelar Mourão e Édina do Prado)

- Criar/alterar infraestrutura AWS real; `terraform apply`/`destroy`.
- Mudanças de IAM/OIDC/Security Groups.
- Instalar ferramentas em runner/máquina compartilhada; registrar o GitLab Runner.
- Alterar permissões do GitLab (acesso de integrantes, proteção de branches, configurações do grupo).
- Criar/excluir repositórios ou branches remotamente.
- Merge em `hml` ou `main` fora do fluxo de Merge Request.
- Deploy real.
- Exclusões relevantes de dados ou histórico.
- Mudanças arquiteturais significativas (ver [checklist-decisoes-desafio.md](checklist-decisoes-desafio.md)).

## Projeto de referência (somente leitura)

O grupo reaproveita padrões e aprendizados de um projeto de CI/CD já validado em homologação/produção (Terraform, EKS/ECR, IAM/OIDC, Docker, Kustomize, GitLab CI/CD, Trivy, merge gate fail-closed, deploy por digest, smoke tests, rollback, Prometheus/Grafana). Regras ao reutilizá-lo:

- **Nunca** copiar identificadores, nomes de cluster, ARNs, IPs, credenciais, Terraform state ou qualquer configuração específica desse projeto de referência.
- **Nunca** modificá-lo — é só leitura.
