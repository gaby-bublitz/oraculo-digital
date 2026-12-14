# Onboarding — devops-infra

Checklist geral (acessos, fluxo de branches, GitLab): ver o repositório `docs` (`onboarding-checklist.md`). Este repositório é mantido pela dupla DevOps (Walquiria e Édina) — ver `docs/plano-atuacao-devops.md` no repositório `docs`.

## Pré-requisitos locais

- Terraform >= 1.6
- kubectl + plugin kustomize (já embutido no kubectl >= 1.21)
- Ansible (para editar/validar playbooks; não é preciso executá-los localmente)
- AWS CLI (sem credenciais reais configuradas nesta fase)

## Validações permitidas sem autorização extra

```bash
terraform fmt -check -recursive terraform/
cd terraform/environments/core && terraform init -backend=false -input=false && terraform validate
kubectl kustomize kubernetes/overlays/hml
kubectl kustomize kubernetes/overlays/prd
ansible-lint ansible/playbooks/*.yml   # se ansible-lint estiver instalado
```

## O que exige autorização explícita

`terraform apply`/`destroy`, qualquer alteração de IAM/OIDC/Security Groups real, execução de playbooks Ansible que alterem uma máquina, instalação de Prometheus/Grafana em cluster real, qualquer deploy real — lista completa em [restricoes-fase-atual.md](https://gitlab.com/devs2blu-hackathon-grupo-02/docs/-/blob/hml/restricoes-fase-atual.md), no repositório `docs`.
