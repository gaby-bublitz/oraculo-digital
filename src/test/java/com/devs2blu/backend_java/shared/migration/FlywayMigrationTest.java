package com.devs2blu.backend_java.shared.migration;

import static org.assertj.core.api.Assertions.assertThat;

import java.nio.charset.StandardCharsets;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.config.YamlMapFactoryBean;
import org.springframework.core.io.ClassPathResource;

class FlywayMigrationTest {

    @Test
    void v1AuthSchemaMigrationExistsAndDefinesExpectedTables() throws Exception {
        ClassPathResource migration = new ClassPathResource("db/migration/V1__init_auth_schema.sql");
        assertThat(migration.exists()).isTrue();

        String sql = migration.getContentAsString(StandardCharsets.UTF_8);
        assertThat(sql)
            .doesNotContainIgnoringCase("CREATE SCHEMA")
            .contains("auth.users")
            .contains("auth.departments")
            .contains("auth.roles")
            .contains("auth.memberships")
            .contains("UUID PRIMARY KEY")
            .contains("TIMESTAMPTZ");
    }

    @Test
    @SuppressWarnings("unchecked")
    void applicationYamlDisablesBaselineOnMigrateAndRemovesHardcodedSecrets() {
        YamlMapFactoryBean yaml = new YamlMapFactoryBean();
        yaml.setResources(new ClassPathResource("application.yml"));
        Map<String, Object> root = yaml.getObject();
        assertThat(root).isNotNull();

        Map<String, Object> spring = (Map<String, Object>) root.get("spring");
        Map<String, Object> flyway = (Map<String, Object>) spring.get("flyway");
        assertThat(flyway.get("baseline-on-migrate")).isEqualTo("${FLYWAY_BASELINE_ON_MIGRATE:false}");
        assertThat(flyway.get("create-schemas")).isEqualTo(false);
        assertThat(flyway.get("default-schema")).isEqualTo("auth");

        Map<String, Object> security = (Map<String, Object>) root.get("security");
        Map<String, Object> jwt = (Map<String, Object>) security.get("jwt");
        Map<String, Object> internal = (Map<String, Object>) security.get("internal");

        assertThat(jwt.get("secret")).isEqualTo("${JWT_SECRET}");
        assertThat(internal.get("rag-java-token")).isEqualTo("${RAG_JAVA_TOKEN}");
        assertThat(internal.get("java-rag-token")).isEqualTo("${JAVA_RAG_TOKEN}");
    }
}