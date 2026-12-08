package com.devs2blu.backend_java.auth.repository;

import com.devs2blu.backend_java.auth.domain.Role;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;

public interface RoleRepository extends JpaRepository<Role, UUID> {}