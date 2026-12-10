package com.devs2blu.backend_java.knowledge.domain;

import java.util.UUID;

public record SourceVersionRecord(
    UUID id,
    UUID sourceId,
    int version,
    String objectKey,
    String contentHash,
    String status,
    boolean current
) {}
