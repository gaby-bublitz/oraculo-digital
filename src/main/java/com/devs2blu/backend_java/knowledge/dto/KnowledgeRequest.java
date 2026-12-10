package com.devs2blu.backend_java.knowledge.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

/** Registro de experiencia profissional (POST /api/knowledge). */
public record KnowledgeRequest(
    @NotBlank @Size(max = 255) String title,
    @NotBlank @Size(max = 20000) String content,
    LocalDate date,
    String visibility,
    @JsonProperty("department_id") UUID departmentId,
    @Valid List<AclRequest> acl
) {
    public record AclRequest(
        @JsonProperty("department_id") UUID departmentId,
        @JsonProperty("role_id") UUID roleId
    ) {}
}
