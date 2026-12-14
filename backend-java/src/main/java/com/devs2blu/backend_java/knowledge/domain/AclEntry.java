package com.devs2blu.backend_java.knowledge.domain;

import java.util.UUID;

/** Regra de acesso de uma fonte restrita. Ao menos departamento ou papel e obrigatorio. */
public record AclEntry(UUID departmentId, UUID roleId) {

    public AclEntry {
        if (departmentId == null && roleId == null) {
            throw new IllegalArgumentException("Cada regra de acesso exige departamento ou papel.");
        }
    }

    /** Formato "departmentId:roleId"; qualquer um dos lados pode ficar vazio (ex.: "uuid:" ou ":uuid"). */
    public static AclEntry parse(String raw) {
        if (raw == null || !raw.contains(":")) {
            throw new IllegalArgumentException("Regra de acesso invalida. Use departmentId:roleId.");
        }
        String[] parts = raw.split(":", -1);
        if (parts.length != 2) {
            throw new IllegalArgumentException("Regra de acesso invalida. Use departmentId:roleId.");
        }
        try {
            UUID department = parts[0].isBlank() ? null : UUID.fromString(parts[0].trim());
            UUID role = parts[1].isBlank() ? null : UUID.fromString(parts[1].trim());
            return new AclEntry(department, role);
        } catch (IllegalArgumentException ex) {
            if (ex.getMessage() != null && ex.getMessage().startsWith("Cada regra")) {
                throw ex;
            }
            throw new IllegalArgumentException("Identificador invalido na regra de acesso.");
        }
    }
}
