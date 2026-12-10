package com.devs2blu.backend_java.knowledge.domain;

import java.time.LocalDate;
import java.util.UUID;

public record SourceRecord(
    UUID id,
    String title,
    String sourceType,
    LocalDate sourceDate,
    UUID createdBy,
    UUID departmentId,
    String visibility,
    boolean active
) {}
