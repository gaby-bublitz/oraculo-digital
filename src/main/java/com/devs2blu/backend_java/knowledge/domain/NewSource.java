package com.devs2blu.backend_java.knowledge.domain;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

/** Metadados de uma nova fonte, ja convertidos pelo controller. */
public record NewSource(
    String title,
    String type,
    LocalDate date,
    String visibility,
    UUID departmentId,
    List<AclEntry> acl
) {
    public NewSource {
        acl = acl == null ? List.of() : List.copyOf(acl);
    }
}
