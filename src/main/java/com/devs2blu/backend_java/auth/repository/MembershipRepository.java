package com.devs2blu.backend_java.auth.repository;

import com.devs2blu.backend_java.auth.domain.Membership;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;

public interface MembershipRepository extends JpaRepository<Membership, UUID> {
	
    List<Membership> findByUserIdAndActiveTrue(UUID userId);
    Optional<Membership> findByUserIdAndDepartmentIdAndRoleId(UUID userId, UUID departmentId, UUID roleId);
}