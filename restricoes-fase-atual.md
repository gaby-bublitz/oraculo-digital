# Restrições ativas nesta fase

> Atualização de 08/12/2026: fase de implementação
> do Oráculo Digital para a Nuvme.

O desafio de negócio foi apresentado e a equipe iniciou
a implementação do MVP.

As regras deste documento aplicam-se a todos os
repositórios do grupo devs2blu-hackathon-grupo-02.

## Em vigor

- Priorizar funcionalidades necessárias ao MVP.
- Utilizar somente documentos e dados fictícios.
- Não comprometer autenticação ou autorização.
- Não adicionar serviços sem necessidade comprovada.
- Não provisionar recursos AWS sem autorização.
- Não alterar recursos de outros grupos.
- Não contornar restrições IAM ou SCP.
- Não expor bancos ou serviços internos publicamente.
- Não versionar credenciais, tokens ou Terraform State.
- Controlar custos da infraestrutura compartilhada.
- Preservar o fluxo de Merge Requests para hml e main.
- Manter consulta e ingestão RAG desabilitadas até
  validação das integrações e dos tokens.

## Impedimento de acesso à AWS

Em 08/12/2026, após a validação da infraestrutura,
foram identificados os seguintes erros:

- Explicit Deny para ec2:DescribeInstances no console.
- InvalidClientTokenId na autenticação AWS STS.
- AuthFailure na consulta EC2 pela AWS CLI.

As credenciais locais e a configuração do perfil
foram verificadas, mas a autenticação permaneceu
indisponível.

A causa administrativa ainda precisa ser confirmada.

Até a regularização:

- Não executar Terraform apply ou destroy.
- Não alterar IAM, credenciais ou Security Groups.
- Não tentar contornar as restrições.
- Manter desenvolvimento e validações locais.
- Preservar os artefatos e evidências existentes.
- Confirmar custos e estado dos recursos com o professor.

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
