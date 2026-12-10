package com.devs2blu.backend_java.knowledge.repository;

import com.devs2blu.backend_java.knowledge.dto.SourceMetadataResponse;
import java.util.Optional;
import java.util.UUID;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DriverManagerDataSource;
import org.springframework.stereotype.Repository;

@Repository
@ConditionalOnProperty(
    name = "knowledge.metadata.enabled",
    havingValue = "true"
)
public class SourceMetadataRepository {

    private final JdbcTemplate jdbc;

    public SourceMetadataRepository(
        @Value("${DB_HOST:localhost}") String host,
        @Value("${DB_PORT:5433}") String port,
        @Value("${DB_NAME:oraculo_digital}") String database,
        @Value("${KNOWLEDGE_DB_USER:app_knowledge}") String user,
        @Value("${KNOWLEDGE_DB_PASSWORD:}") String password
    ) {
        if (password.isBlank()) {
            throw new IllegalStateException(
                "Knowledge database credentials unavailable"
            );
        }

        var dataSource = new DriverManagerDataSource();

        dataSource.setDriverClassName("org.postgresql.Driver");
        dataSource.setUrl(
            "jdbc:postgresql://" + host + ":" + port + "/" + database
        );
        dataSource.setUsername(user);
        dataSource.setPassword(password);

        this.jdbc = new JdbcTemplate(dataSource);
        this.jdbc.setQueryTimeout(10);
    }

    public Optional<SourceMetadataResponse> findMetadata(
        UUID sourceId,
        UUID versionId
    ) {
        return jdbc.query("""
            SELECT
                s.id AS source_id,
                sv.id AS source_version_id,
                sv.object_key,
                sv.content_hash,
                sv.media_type
            FROM knowledge.sources s
            JOIN knowledge.source_versions sv
              ON sv.source_id = s.id
            WHERE s.id = ?
              AND sv.id = ?
              AND s.active = true
              AND sv.status IN (
                  'pending', 'processing', 'completed'
              )
            """,
            (rs, rowNum) -> new SourceMetadataResponse(
                rs.getObject("source_id", UUID.class),
                rs.getObject("source_version_id", UUID.class),
                rs.getString("object_key"),
                rs.getString("content_hash"),
                rs.getString("media_type")
            ),
            sourceId,
            versionId
        ).stream().findFirst();
    }
}
