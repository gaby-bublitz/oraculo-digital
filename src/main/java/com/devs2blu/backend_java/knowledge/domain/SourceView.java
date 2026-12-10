package com.devs2blu.backend_java.knowledge.domain;

import java.time.LocalDate;
import java.util.UUID;

/** Fonte com sua versao mais recente (para listagem). */
public record SourceView(
    UUID sourceId,
    UUID versionId,
    int version,
    String title,
    String type,
    LocalDate date,
    String visibility,
    boolean active,
    UUID createdBy,
    String status,
    boolean current
) {}
