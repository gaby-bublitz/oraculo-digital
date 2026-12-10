# Dicionário de Dados - Oráculo Digital

## Schema auth - Gaby

### users
- id UUID PK
- name VARCHAR(150)
- email VARCHAR(255) UNIQUE
- password_hash TEXT
- active BOOLEAN
- created_at TIMESTAMPTZ
- updated_at TIMESTAMPTZ

### departments
- id UUID PK
- name VARCHAR(100) UNIQUE
- active BOOLEAN

### roles
- id UUID PK
- name VARCHAR(100) UNIQUE
- description TEXT

### memberships
- id UUID PK
- user_id UUID FK users
- department_id UUID FK departments
- role_id UUID FK roles
- active BOOLEAN

UNIQUE (user_id, department_id, role_id)

## Schema knowledge - Vini

### sources
- id UUID PK
- title VARCHAR(255)
- source_type VARCHAR(30)
- source_date DATE
- created_by UUID
- department_id UUID
- visibility VARCHAR(20)
- active BOOLEAN
- created_at TIMESTAMPTZ
- updated_at TIMESTAMPTZ

Tipos: document, whatsapp, email, experience.
Visibilidade: internal, restricted.

### source_versions
- id UUID PK
- source_id UUID FK sources
- version INTEGER
- object_key TEXT
- content_hash VARCHAR(64)
- status VARCHAR(30)
- is_current BOOLEAN
- created_at TIMESTAMPTZ

UNIQUE (source_id, version)

Apenas uma versão corrente por fonte.
Ativar somente após indexação bem-sucedida.

### source_acl
- id UUID PK
- source_id UUID FK sources
- department_id UUID NULL
- role_id UUID NULL
- created_at TIMESTAMPTZ

Ao menos um departamento ou papel obrigatório.
Quando ambos forem preenchidos, devem corresponder
ao mesmo vínculo ativo do usuário.

## Schema rag - Walquiria

### chunks
- id UUID PK
- source_id UUID
- source_version_id UUID
- chunk_index INTEGER
- content TEXT
- content_hash VARCHAR(64)
- locator TEXT
- embedding VECTOR(1024)
- embedding_model VARCHAR(150)
- created_at TIMESTAMPTZ

UNIQUE (source_version_id, chunk_index)

### ingestion_jobs
- id UUID PK
- source_id UUID
- source_version_id UUID
- status VARCHAR(30)
- chunks_count INTEGER
- error_message TEXT
- started_at TIMESTAMPTZ
- finished_at TIMESTAMPTZ
- created_at TIMESTAMPTZ

Status: pending, processing, completed, failed.

## Schema chat - Pedro (opcional)

### conversations
- id UUID PK
- user_id UUID
- title VARCHAR(255)
- created_at TIMESTAMPTZ

### messages
- id UUID PK
- conversation_id UUID FK conversations
- question TEXT
- answer TEXT
- status VARCHAR(30)
- created_at TIMESTAMPTZ

Status: answered, conflict, insufficient_evidence.

### message_sources
- id UUID PK
- message_id UUID FK messages
- source_id UUID
- source_version_id UUID
- chunk_id UUID
- created_at TIMESTAMPTZ

## Regras de segurança

- PKs e campos obrigatórios NOT NULL.
- Senhas armazenadas com hash seguro.
- Autorizações verificadas pela API Java.
- Filtrar fontes e versões autorizadas antes da busca.
- Não misturar embeddings de modelos diferentes.
- Não recuperar fontes desativadas ou revogadas.
- Falhar fechado se a autorização estiver indisponível.
- Revalidar permissões ao consultar histórico.
- Não registrar tokens ou senhas nos logs.
- Utilizar exclusivamente dados fictícios no MVP.

Modelo proposto para validação dos responsáveis.
