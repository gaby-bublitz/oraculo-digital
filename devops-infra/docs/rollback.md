# Rollback

Nenhum recurso real foi provisionado ainda — este documento descreve o procedimento para quando houver deploy real.

## Aplicação (Kubernetes)

```bash
kubectl rollout undo deployment/app -n hml   # ou -n prd
kubectl rollout status deployment/app -n hml
```

PRD só promove digests já aprovados em HML — rollback em PRD normalmente significa voltar ao digest anterior, não reconstruir imagem.

## Infraestrutura (Terraform)

Rollback de infraestrutura é reverter o commit que alterou o `.tf` e rodar `terraform apply` novamente (sempre com `plan` revisado antes, e autorização explícita). Nunca usar `terraform apply` de um estado antigo sem revisar o `plan` primeiro — pode destruir recursos criados depois.

## Registro

Todo rollback real deve ser registrado (data, motivo, quem autorizou) neste repositório, em um novo arquivo `devops-infra/docs/incidentes/AAAA-MM-DD-descricao.md`.
