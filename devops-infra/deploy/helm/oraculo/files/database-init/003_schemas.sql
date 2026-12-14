CREATE SCHEMA auth AUTHORIZATION app_auth;
CREATE SCHEMA knowledge AUTHORIZATION app_knowledge;
CREATE SCHEMA rag AUTHORIZATION app_rag;
CREATE SCHEMA chat AUTHORIZATION app_chat;

COMMENT ON SCHEMA auth IS
'Autenticacao, usuarios, departamentos e papeis';

COMMENT ON SCHEMA knowledge IS
'Fontes de conhecimento, metadados e acesso';

COMMENT ON SCHEMA rag IS
'Ingestao, chunks, embeddings e recuperacao';

COMMENT ON SCHEMA chat IS
'Conversas, mensagens e evidencias';
