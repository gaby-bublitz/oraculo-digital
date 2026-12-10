# Arquitetura prevista

> Atualização de 08/12/2026: Documento histórico da fase de preparação. Consultar [arquitetura-atual.md](arquitetura-atual.md) para a arquitetura atual.

Visão preliminar — será ajustada quando o desafio de negócio for apresentado. Nada aqui é definitivo.

## Aplicações

| Camada | Tecnologia | Observações |
|---|---|---|
| Backend Java | Spring Boot | versão definitiva a decidir com a equipe Java, priorizando versões LTS suportadas e sem CVEs conhecidas |
| Backend C# | ASP.NET Core | versão definitiva a decidir com a equipe C#, mesmo critério |
| Frontend | Flutter | Web, Mobile ou ambos — a decidir após o desafio |

## Integração Java ↔ C#

Depende do desafio. Ao decidir, avaliar:
- Separação de responsabilidades entre os dois backends.
- Contrato REST/OpenAPI versionado entre eles.
- Comunicação síncrona simples (REST) como padrão — **não** introduzir mensageria, API Gateway, service mesh ou microsserviços adicionais sem necessidade comprovada pelo próprio desafio.

## Frontend Flutter

Se Web: Docker + Nginx, deploy no EKS como os demais serviços.
Se Mobile: build/distribuição fora do escopo do EKS (empacotamento nativo).
Decisão formal fica para quando o desafio for conhecido — ver [checklist-decisoes-desafio.md](checklist-decisoes-desafio.md).

## Infraestrutura (visão alvo, não provisionada ainda)

- VPC + subnets, Security Groups.
- Amazon EKS (um cluster, namespaces `hml` e `prd`).
- Amazon ECR (um repositório de imagem por aplicação).
- IAM + OIDC GitLab↔AWS (credenciais temporárias, sem chaves de longa duração).
- Load Balancer + DNS/HTTPS.
- Opcional, conforme o desafio: RDS/Aurora (Postgres ou MySQL), S3, EBS, Secrets Manager/Parameter Store.

Ver os módulos em [devops-infra/terraform/modules/](../devops-infra/terraform/modules/).

## Restrições de ambiente

Conta AWS SENAC é compartilhada entre grupos: IAM/SCP restritivos, tipos de instância e capacidade limitados, orçamento controlado. Nunca presumir recursos disponíveis; validar antes de qualquer `apply`. Nunca tocar em recursos de outros grupos.
