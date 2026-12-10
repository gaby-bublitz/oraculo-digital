package com.devs2blu.backend_java.knowledge.config;

import javax.sql.DataSource;
import org.flywaydb.core.Flyway;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.InitializingBean;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

/**
 * Executa as migrations do schema knowledge com o usuario app_knowledge.
 * Nao e declarado como bean {@code Flyway} de proposito: isso desligaria o Flyway automatico do modulo auth.
 */
@Component
public class KnowledgeMigrationRunner implements InitializingBean {

    private static final Logger log = LoggerFactory.getLogger(KnowledgeMigrationRunner.class);

    private final DataSource knowledgeDataSource;
    private final boolean enabled;
    private final boolean baselineOnMigrate;

    public KnowledgeMigrationRunner(
        @Qualifier("knowledgeDataSource") DataSource knowledgeDataSource,
        @Value("${knowledge.flyway.enabled:true}") boolean enabled,
        @Value("${knowledge.flyway.baseline-on-migrate:false}") boolean baselineOnMigrate
    ) {
        this.knowledgeDataSource = knowledgeDataSource;
        this.enabled = enabled;
        this.baselineOnMigrate = baselineOnMigrate;
    }

    @Override
    public void afterPropertiesSet() {
        if (!enabled) {
            log.info("Migrations do schema knowledge desabilitadas.");
            return;
        }
        Flyway flyway = Flyway.configure()
            .dataSource(knowledgeDataSource)
            .schemas("knowledge")
            .defaultSchema("knowledge")
            .createSchemas(false)
            .locations("classpath:db/knowledge-migration")
            // baseline 0: se as tabelas ja existem (criadas manualmente), a V1 (IF NOT EXISTS) ainda roda e e idempotente.
            .baselineOnMigrate(baselineOnMigrate)
            .baselineVersion("0")
            .load();
        var result = flyway.migrate();
        log.info("Migrations knowledge aplicadas: {}", result.migrationsExecuted);
    }
}
