package com.devs2blu.backend_java.knowledge.migration;

import static org.assertj.core.api.Assertions.assertThat;

import java.nio.charset.StandardCharsets;
import org.junit.jupiter.api.Test;
import org.springframework.core.io.ClassPathResource;

class KnowledgeMigrationTest {

    @Test
    void v1KnowledgeMigrationDefinesDictionaryTablesAndConstraints() throws Exception {
        ClassPathResource migration = new ClassPathResource("db/knowledge-migration/V1__init_knowledge_schema.sql");
        assertThat(migration.exists()).isTrue();

        String sql = migration.getContentAsString(StandardCharsets.UTF_8);
        assertThat(sql)
            .doesNotContainIgnoringCase("CREATE SCHEMA")
            .contains("knowledge.sources")
            .contains("knowledge.source_versions")
            .contains("knowledge.source_acl")
            .contains("'document', 'whatsapp', 'email', 'experience'")
            .contains("'internal', 'restricted'")
            .contains("UNIQUE (source_id, version)")
            .contains("WHERE is_current")
            .contains("department_id IS NOT NULL OR role_id IS NOT NULL")
            .contains("GRANT SELECT");
    }

    @Test
    void knowledgeMigrationsLiveOutsideTheAuthFlywayLocation() throws Exception {
        // Flyway do auth le classpath:db/migration recursivamente; o knowledge usa pasta propria.
        assertThat(new ClassPathResource("db/migration/V1__init_knowledge_schema.sql").exists()).isFalse();
    }
}
