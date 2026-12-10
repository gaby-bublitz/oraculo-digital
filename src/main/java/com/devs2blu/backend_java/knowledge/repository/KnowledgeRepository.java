package com.devs2blu.backend_java.knowledge.repository;

import com.devs2blu.backend_java.knowledge.domain.AclEntry;
import com.devs2blu.backend_java.knowledge.domain.SourceRecord;
import com.devs2blu.backend_java.knowledge.domain.SourceVersionRecord;
import com.devs2blu.backend_java.knowledge.domain.SourceView;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import javax.sql.DataSource;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.jdbc.datasource.DataSourceTransactionManager;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.support.TransactionTemplate;

/**
 * Acesso ao schema knowledge via JdbcClient, com o usuario app_knowledge.
 * O gerenciador de transacao e interno (nao e bean) para nao substituir o do JPA do modulo auth.
 */
@Repository
public class KnowledgeRepository {

    private static final String VIEW_SELECT = """
        SELECT s.id, s.title, s.source_type, s.source_date, s.visibility, s.active, s.created_by,
               v.id AS version_id, v.version, v.status, v.is_current
        FROM knowledge.sources s
        JOIN LATERAL (
            SELECT sv.id, sv.version, sv.status, sv.is_current
            FROM knowledge.source_versions sv
            WHERE sv.source_id = s.id
            ORDER BY sv.version DESC
            LIMIT 1
        ) v ON TRUE
        """;

    private static final RowMapper<SourceView> VIEW_MAPPER = (rs, i) -> new SourceView(
        rs.getObject("id", UUID.class),
        rs.getObject("version_id", UUID.class),
        rs.getInt("version"),
        rs.getString("title"),
        rs.getString("source_type"),
        rs.getObject("source_date", LocalDate.class),
        rs.getString("visibility"),
        rs.getBoolean("active"),
        rs.getObject("created_by", UUID.class),
        rs.getString("status"),
        rs.getBoolean("is_current")
    );

    private final JdbcClient jdbc;
    private final TransactionTemplate tx;

    public KnowledgeRepository(@Qualifier("knowledgeDataSource") DataSource knowledgeDataSource) {
        this.jdbc = JdbcClient.create(knowledgeDataSource);
        this.tx = new TransactionTemplate(new DataSourceTransactionManager(knowledgeDataSource));
    }

    /** Cria fonte, regras de acesso e a primeira versao (pending, nao corrente) na mesma transacao. */
    public void createSource(SourceRecord source, List<AclEntry> acl, SourceVersionRecord version) {
        tx.executeWithoutResult(status -> {
            jdbc.sql("""
                INSERT INTO knowledge.sources
                    (id, title, source_type, source_date, created_by, department_id, visibility, active)
                VALUES (:id, :title, :type, :date, :createdBy, :departmentId, :visibility, TRUE)
                """)
                .param("id", source.id())
                .param("title", source.title())
                .param("type", source.sourceType())
                .param("date", source.sourceDate())
                .param("createdBy", source.createdBy())
                .param("departmentId", source.departmentId(), java.sql.Types.OTHER)
                .param("visibility", source.visibility())
                .update();

            for (AclEntry entry : acl) {
                jdbc.sql("""
                    INSERT INTO knowledge.source_acl (id, source_id, department_id, role_id)
                    VALUES (:id, :sourceId, :departmentId, :roleId)
                    """)
                    .param("id", UUID.randomUUID())
                    .param("sourceId", source.id())
                    .param("departmentId", entry.departmentId(), java.sql.Types.OTHER)
                    .param("roleId", entry.roleId(), java.sql.Types.OTHER)
                    .update();
            }

            insertVersion(version);
        });
    }

    private void insertVersion(SourceVersionRecord v) {
        jdbc.sql("""
            INSERT INTO knowledge.source_versions
                (id, source_id, version, object_key, content_hash, media_type, status, is_current)
            VALUES (:id, :sourceId, :version, :objectKey, :hash, :mediaType, :status, FALSE)
            """)
            .param("id", v.id())
            .param("sourceId", v.sourceId())
            .param("version", v.version())
            .param("objectKey", v.objectKey())
            .param("hash", v.contentHash())
            .param("mediaType", v.mediaType())
            .param("status", v.status())
            .update();
    }

    public void updateVersionStatus(UUID versionId, String status) {
        jdbc.sql("UPDATE knowledge.source_versions SET status = :status WHERE id = :id")
            .param("status", status)
            .param("id", versionId)
            .update();
    }

    /** Ativa a versao somente apos indexacao bem-sucedida: unica corrente por fonte. */
    public void markVersionCompleted(UUID sourceId, UUID versionId) {
        tx.executeWithoutResult(status -> {
            jdbc.sql("UPDATE knowledge.source_versions SET is_current = FALSE WHERE source_id = :sourceId AND is_current")
                .param("sourceId", sourceId)
                .update();
            jdbc.sql("UPDATE knowledge.source_versions SET status = 'completed', is_current = TRUE WHERE id = :id")
                .param("id", versionId)
                .update();
            jdbc.sql("UPDATE knowledge.sources SET updated_at = NOW() WHERE id = :id")
                .param("id", sourceId)
                .update();
        });
    }

    public void deactivate(UUID sourceId) {
        jdbc.sql("UPDATE knowledge.sources SET active = FALSE, updated_at = NOW() WHERE id = :id")
            .param("id", sourceId)
            .update();
    }

    public Optional<SourceRecord> findSource(UUID id) {
        return jdbc.sql("""
            SELECT id, title, source_type, source_date, created_by, department_id, visibility, active
            FROM knowledge.sources WHERE id = :id
            """)
            .param("id", id)
            .query((ResultSet rs, int i) -> mapSource(rs))
            .optional();
    }

    public Optional<SourceVersionRecord> findLatestVersion(UUID sourceId) {
        return jdbc.sql("""
            SELECT id, source_id, version, object_key, content_hash, media_type, status, is_current
            FROM knowledge.source_versions
            WHERE source_id = :sourceId
            ORDER BY version DESC
            LIMIT 1
            """)
            .param("sourceId", sourceId)
            .query((rs, i) -> new SourceVersionRecord(
                rs.getObject("id", UUID.class),
                rs.getObject("source_id", UUID.class),
                rs.getInt("version"),
                rs.getString("object_key"),
                rs.getString("content_hash"),
                rs.getString("media_type"),
                rs.getString("status"),
                rs.getBoolean("is_current")
            ))
            .optional();
    }

    public List<SourceView> findAllViews() {
        return jdbc.sql(VIEW_SELECT + " ORDER BY s.created_at DESC")
            .query(VIEW_MAPPER)
            .list();
    }

    public List<SourceView> findViewsByCreator(UUID userId) {
        return jdbc.sql(VIEW_SELECT + " WHERE s.created_by = :userId ORDER BY s.created_at DESC")
            .param("userId", userId)
            .query(VIEW_MAPPER)
            .list();
    }

    public List<SourceView> findViewsByIds(Collection<UUID> ids) {
        if (ids.isEmpty()) {
            return List.of();
        }
        return jdbc.sql(VIEW_SELECT + " WHERE s.id IN (:ids) AND s.active = TRUE ORDER BY s.created_at DESC")
            .param("ids", ids)
            .query(VIEW_MAPPER)
            .list();
    }

    private static SourceRecord mapSource(ResultSet rs) throws SQLException {
        return new SourceRecord(
            rs.getObject("id", UUID.class),
            rs.getString("title"),
            rs.getString("source_type"),
            rs.getObject("source_date", LocalDate.class),
            rs.getObject("created_by", UUID.class),
            rs.getObject("department_id", UUID.class),
            rs.getString("visibility"),
            rs.getBoolean("active")
        );
    }
}
