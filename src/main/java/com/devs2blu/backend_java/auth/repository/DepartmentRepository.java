package com.devs2blu.backend_java.auth.repository;

import com.devs2blu.backend_java.auth.domain.Department;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;

public interface DepartmentRepository extends JpaRepository<Department, UUID> {

    boolean existsByNameIgnoreCase(String name);

    Optional<Department> findByNameIgnoreCase(String name);

    List<Department> findByActiveTrueOrderByNameAsc();
}