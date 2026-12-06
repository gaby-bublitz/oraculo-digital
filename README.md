# devops-infra

Infraestrutura como código do Grupo 02: Terraform, Ansible, Kubernetes, observabilidade e pipelines. Repositório mantido pela dupla DevOps (Walquiria de Avelar Mourão e Édina do Prado).

Ver [../CLAUDE.md](../CLAUDE.md) para contexto completo, restrições e regras de autorização.

## Terraform

`terraform/modules/` contém módulos parametrizados e reutilizáveis (vpc, security-groups, eks, ecr, iam-oidc, load-balancer, rds, s3). `terraform/environments/hml` e `terraform/environments/prd` compõem os módulos com valores próprios de cada ambiente.

Nenhum valor real da conta AWS SENAC está preenchido — todos os `.tfvars` são exemplos (`*.tfvars.example`). Antes de qualquer `apply`:

```bash
cd terraform/environments/hml
terraform init
terraform validate
terraform plan -var-file=terraform.tfvars   # revisar sempre antes de qualquer apply
```

`apply`/`destroy` exigem autorização explícita — ver CLAUDE.md.

## Ansible

`ansible/roles/` contém roles idempotentes para preparar runners/VMs (`docker`, `aws_cli`, `kubectl`, `helm`, `gitlab_runner`) e um role `preflight_checks` para validar conectividade/pré-requisitos sem alterar nada. Nenhum playbook é executado nesta fase sem autorização.

```bash
cd ansible
ansible-lint playbooks/*.yml   # validação de sintaxe, não executa nada
```

## Kubernetes

`kubernetes/base/` tem os manifests Kustomize comuns; `kubernetes/overlays/hml` e `kubernetes/overlays/prd` ajustam namespace e réplicas por ambiente. Nada é aplicado a um cluster real nesta fase.

## Observabilidade

`observability/prometheus/` e `observability/grafana/` têm `values.yaml` de exemplo para instalação via Helm — opcional, só quando a capacidade do cluster for validada.

## GitLab CI

`gitlab-ci/templates/` tem um template por stack (Java, C#, Flutter) com os estágios `Validate → Test → Build → Security → Code Review → Merge Gate → Publish → Deploy → Smoke Test`, para cada repositório de aplicação incluir via `include:`.
