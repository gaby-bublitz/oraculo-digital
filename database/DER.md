# Oráculo Digital - Modelo Entidade-Relacionamento

Equipe: Deployers - Grupo 02
Arquitetura: Walquiria Avelar
Versão: 1.0 - Proposta

## Diagrama

```mermaid
erDiagram
    USERS ||--o{ MEMBERSHIPS : possui
    DEPARTMENTS ||--o{ MEMBERSHIPS : vincula
    ROLES ||--o{ MEMBERSHIPS : define

    USERS ||--o{ SOURCES : cadastra
    SOURCES ||--o{ SOURCE_VERSIONS : versiona
    SOURCES ||--o{ SOURCE_ACL : restringe

    DEPARTMENTS o|--o{ SOURCE_ACL : autoriza
    ROLES o|--o{ SOURCE_ACL : autoriza

    SOURCE_VERSIONS ||--o{ CHUNKS : fragmenta
    SOURCE_VERSIONS ||--o{ INGESTION_JOBS : indexa

    USERS ||--o{ CONVERSATIONS : inicia
    CONVERSATIONS ||--o{ MESSAGES : contem
    MESSAGES ||--o{ MESSAGE_SOURCES : referencia
    CHUNKS ||--o{ MESSAGE_SOURCES : fundamenta
```

## Responsabilidades

| Schema | Responsavel | Tecnologia |
|--------|-------------|------------|
| auth | Gaby | Java |
| knowledge | Vini | Java |
| rag | Walquiria | Python |
| chat | Pedro | C# |

Relacionamentos entre schemas são lógicos,
validados pelos serviços, sem foreign keys
entre domínios.

As migrations físicas pertencem aos respectivos
repositórios de aplicação.

## Padrões

- PostgreSQL 16
- pgvector
- UUID para identificadores
- TIMESTAMPTZ para auditoria
- snake_case para nomenclatura
- VECTOR(1024), sujeito ao modelo de IA aprovado
- Histórico de chat opcional no MVP
