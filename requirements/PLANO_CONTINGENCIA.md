# Plano de Contingência — Oráculo Digital

Data: 08/12/2026
Equipe: Deployers — Grupo 02

## Plano A — Amazon Bedrock autorizado

Status: alternativa preparada, não selecionada atualmente.

- Amazon Nova Lite para geração de respostas.
- Titan V2 para embeddings de 1024 dimensões.
- Manter PostgreSQL, S3 e Kubernetes K3s.
- Testes com mocks concluídos.
- Inferência real impedida por restrição IAM.
- Reavaliar somente mediante autorização institucional.

## Plano B — Ampliação da EC2 autorizada

Status: selecionado e parcialmente implantado.

- Ampliação da EC2 de t3.small para t3.large autorizada.
- Backup PostgreSQL realizado antes da alteração.
- Ollama implantado no Kubernetes K3s.
- BGE-M3 e Qwen 2.5 3B disponíveis.
- Inferência real validada para ambos os modelos.
- Limites de recursos configurados para o Ollama.
- Validação de capacidade simultânea ainda pendente.
- Deployment do RAG preparado localmente.

## Plano C — Desenvolvimento local ou híbrido

Status: contingência temporária durante bloqueio da AWS.

- Preservar os recursos AWS existentes.
- Executar Ollama localmente quando necessário.
- Utilizar PostgreSQL e pgvector locais.
- Utilizar Docker Compose para desenvolvimento.
- Validar integração entre serviços localmente.
- Utilizar exclusivamente documentos fictícios.
- Não realizar novas alterações na AWS sem autorização.
- Retomar o Plano B após regularização do acesso.

## Restrições de segurança

- Não contornar SCP ou IAM.
- Não alterar recursos de outros grupos.
- Não expor o banco publicamente.
- Não comprometer autenticação ou autorização.
- Não misturar embeddings de modelos diferentes.
- Reindexar documentos se houver troca de modelo.
- Controlar custos dos recursos AWS.

## Situação atual

- Plano B selecionado após autorização de ampliação da EC2.
- Ollama validado com modelos reais na AWS.
- Bedrock preparado e validado com mocks.
- 75 testes automatizados do RAG aprovados.
- Banco vetorial sem registros de teste na última verificação.
- Imagem Docker construída, testada e exportada.
- Manifestos e scripts versionados na hml.
- Acesso AWS posteriormente bloqueado.
- Atividades locais mantidas para continuidade da entrega.

O Plano C permanece disponível enquanto o acesso
institucional não for regularizado.

A retomada do deployment depende da autorização,
disponibilidade da infraestrutura e alinhamento da equipe.
