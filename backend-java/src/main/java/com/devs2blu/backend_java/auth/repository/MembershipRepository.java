package com.devs2blu.backend_java.auth.repository;

import com.devs2blu.backend_java.auth.domain.Membership;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface MembershipRepository extends JpaRepository<Membership, UUID> {

    List<Membership> findByUserIdAndActiveTrue(UUID userId);

    Optional<Membership> findByUserIdAndDepartmentIdAndRoleId(UUID userId, UUID departmentId, UUID roleId);

    interface AuthorizedSourceProjection {
        UUID getSourceId();
        UUID getSourceVersionId();
        String getType();
        String getTitle();
        LocalDate getDate();
    }

    @Query(value = """
        SELECT DISTINCT
            s.id AS "sourceId",
            sv.id AS "sourceVersionId",
            s.source_type AS "type",
            s.title AS "title",
            s.source_date AS "date"
        FROM knowledge.sources s
        INNER JOIN knowledge.source_versions sv
            ON sv.source_id = s.id
           AND sv.is_current = true
           AND sv.status = 'completed'
        WHERE s.active = true
          AND (
              s.visibility = 'internal'
              OR (
                  s.visibility = 'restricted'
                  AND EXISTS (
                      SELECT 1
                      FROM knowledge.source_acl acl
                      INNER JOIN auth.memberships m
                          ON m.user_id = :userId
                         AND m.active = true
                      INNER JOIN auth.departments d
                          ON d.id = m.department_id
                         AND d.active = true
                      WHERE acl.source_id = s.id
                        AND (acl.department_id IS NULL OR acl.department_id = m.department_id)
                        AND (acl.role_id IS NULL OR acl.role_id = m.role_id)
                  )
              )
          )
        """, nativeQuery = true)
    List<AuthorizedSourceProjection> findAuthorizedSourcesByUserId(@Param("userId") UUID userId);
}