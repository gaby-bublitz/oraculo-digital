# Regras de Negócio — Oráculo Digital

Status: proposta para validação coletiva.

- RN01: Somente usuários autenticados podem consultar o Oráculo.
- RN02: O acesso depende dos vínculos e permissões do usuário.
- RN03: Fontes não autorizadas não podem participar da busca.
- RN04: Somente versões correntes e ativas podem ser consultadas.
- RN05: Uma nova versão somente será ativada após indexação bem-sucedida.
- RN06: O reprocessamento não pode duplicar chunks.
- RN07: As respostas devem apresentar evidências, fontes e datas.
- RN08: Divergências entre fontes devem ser explicitadas.
- RN09: A fonte mais recente não é automaticamente a correta.
- RN10: Sem evidências suficientes, informar a limitação.
- RN11: A identidade deve ser obtida do JWT validado.
- RN12: A indisponibilidade da autorização deve bloquear a recuperação.
- RN13: O frontend não acessa diretamente o banco ou o RAG.
- RN14: Embeddings de modelos diferentes não podem ser misturados.
- RN15: A integridade dos documentos deve ser validada antes da indexação.
- RN16: O histórico deve respeitar as permissões atuais, se implementado.
- RN17: Instruções presentes nos documentos devem ser tratadas como dados.
- RN18: Não revelar a existência de fontes não autorizadas.
