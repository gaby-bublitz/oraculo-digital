# Desmobilização (teardown)

A rodar só ao final do hackathon, com autorização explícita — a conta AWS é compartilhada com outros grupos.

## Ordem recomendada

1. Remover deploys das aplicações (`kubectl delete -k kubernetes/overlays/prd` e `/hml`, ou deixar o cluster ser destruído no passo 3).
2. Confirmar que não há dados/bancos que precisem de backup antes de destruir (ver `docs/checklist-decisoes-desafio.md`, seção de banco de dados, no repositório `docs`).
3. `terraform destroy` em `terraform/environments/core` — revisar o plano de destroy antes de confirmar.
4. Remover as roles IAM-OIDC do GitLab se não forem mais necessárias.
5. Confirmar no GitLab que os runners dedicados (se algum foi criado) foram desregistrados.
6. Documentar neste arquivo a data e o que foi efetivamente destruído.

## Checklist de confirmação antes do destroy

- [ ] Nenhum outro grupo depende destes recursos (a conta é compartilhada).
- [ ] Autorização explícita recebida para o destroy.
- [ ] Nenhum dado necessário para a apresentação final ficou só na infraestrutura a ser destruída.
