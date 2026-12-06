# devops-infra

Infraestrutura como código do Grupo 02 (Hackathon SENAC): Terraform, Ansible, Kubernetes, observabilidade e templates de pipeline GitLab CI.

## Equipe responsável

Walquiria de Avelar Mourão e Édina do Prado (DevOps/DevSecOps) — atribuições idênticas e compartilhadas, sem hierarquia entre elas.

## Documentação compartilhada

Arquitetura, estratégia de branches, onboarding e restrições da fase atual ficam no repositório [docs](https://gitlab.com/devs2blu-hackathon-grupo-02/docs) — em especial [restricoes-fase-atual.md](https://gitlab.com/devs2blu-hackathon-grupo-02/docs/-/blob/hml/restricoes-fase-atual.md) para o que exige autorização explícita.

## Clonar o repositório

```bash
git clone git@gitlab.com:devs2blu-hackathon-grupo-02/devops-infra.git
```

## Branches e fluxo de Merge Request

`hml` e `main` são as únicas branches permanentes, ambas protegidas. Fluxo completo (criação de branch, Merge Gate, critérios de aprovação) em [estrategia-git.md](https://gitlab.com/devs2blu-hackathon-grupo-02/docs/-/blob/hml/estrategia-git.md).

## Terraform

`terraform/modules/` contém módulos parametrizados e reutilizáveis (vpc, security-groups, eks, ecr, iam-oidc, load-balancer, rds, s3). `terraform/environments/core/` compõe esses módulos em um único ambiente: uma VPC, um cluster EKS compartilhado e um ECR por aplicação — `hml` e `prd` são **namespaces** dentro desse mesmo cluster, não ambientes/clusters separados (duas roles IAM-OIDC distintas, `iam_oidc_ci_hml` e `iam_oidc_ci_prd`, diferenciadas por `allowed_ref_pattern`, autenticam cada pipeline).

Nenhum valor real da conta AWS SENAC está preenchido — todos os `.tfvars` são exemplos (`*.tfvars.example`). Validação de sintaxe, sem provisionar nada:

```bash
cd terraform/environments/core
terraform init -backend=false -input=false
terraform validate
terraform fmt -check -recursive ../../
```

`terraform plan` é permitido para revisão. `apply`/`destroy` exigem autorização explícita — ver [restricoes-fase-atual.md](https://gitlab.com/devs2blu-hackathon-grupo-02/docs/-/blob/hml/restricoes-fase-atual.md).

## Ansible

`ansible/roles/` contém roles idempotentes para preparar runners/VMs (`docker`, `aws_cli`, `kubectl`, `helm`, `gitlab_runner`) e um role `preflight_checks` para validar conectividade/pré-requisitos sem alterar nada. Nenhum playbook é executado nesta fase sem autorização explícita.

```bash
cd ansible
export ANSIBLE_CONFIG="$(pwd)/ansible.cfg"
ansible-playbook --syntax-check -i inventories/hml/hosts.yml playbooks/site.yml
ansible-lint
```

## Kubernetes

`kubernetes/base/` tem os manifests Kustomize comuns; `kubernetes/overlays/hml` e `kubernetes/overlays/prd` ajustam namespace e número de réplicas dentro do mesmo cluster EKS. Nada é aplicado a um cluster real nesta fase.

```bash
kubectl kustomize kubernetes/overlays/hml
kubectl kustomize kubernetes/overlays/prd
```

## Observabilidade

`observability/prometheus/` e `observability/grafana/` têm `values.yaml` de exemplo para instalação via Helm — opcional, só quando a capacidade do cluster for validada.

## GitLab CI

`gitlab-ci/templates/` tem um template por estágio/stack (`stages.yml`, `security.yml`, `merge-gate.yml`, `deploy.yml`, `java.yml`, `csharp.yml`, `flutter.yml`), cobrindo `Validate → Test → Build → Security → Code Review → Merge Gate → Publish → Deploy → Smoke Test`. Cada repositório de aplicação inclui os templates que precisa via `include: project:`.

A pipeline deste próprio repositório (`.gitlab-ci.yml`) só faz validação estática (Terraform, Kustomize, ansible-lint, yamllint) — nunca `apply`/`destroy`, nunca publica imagem nem faz deploy.
