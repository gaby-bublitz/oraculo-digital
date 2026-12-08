# Plano de Contingência — Oráculo Digital

Data: 08/12/2026
Equipe: Deployers — Grupo 02

## Plano A — Amazon Bedrock autorizado

- Amazon Nova Lite para geração de respostas.
- Titan V2 para embeddings de 1024 dimensões.
- Manter PostgreSQL, S3 e Kubernetes K3s.
- Validar permissões IAM, custos e desempenho.
- Evitar consumo de memória local pelos modelos.

## Plano B — Ampliação da EC2 autorizada

- Executar Ollama na infraestrutura compartilhada.
- Utilizar BGE-M3 e Qwen 2.5 3B.
- Validar consumo de memória e processamento.
- Configurar limites de recursos no Kubernetes.

## Plano C — Nenhuma autorização adicional

- Manter EC2 t3.small.
- Manter PostgreSQL no Kubernetes K3s.
- Executar Ollama localmente.
- Distribuir aplicações conforme capacidade.
- Utilizar Docker Compose para desenvolvimento.
- Validar integração entre serviços localmente.

## Restrições de segurança

- Não contornar SCP ou IAM.
- Não alterar recursos de outros grupos.
- Não expor o banco publicamente.
- Não comprometer autenticação ou autorização.
- Não misturar embeddings de modelos diferentes.
- Reindexar documentos se houver troca de modelo.
- Controlar custos dos recursos AWS.

## Situação atual

- Ollama validado com modelos reais.
- Bedrock preparado e validado com mocks.
- 73 testes automatizados aprovados.
- Banco vetorial sem registros de teste.
- Solicitação de liberação encaminhada ao professor.
- Aguardando autorização institucional.

A escolha definitiva depende das permissões,
capacidade disponível e validação da equipe.
