package com.devs2blu.backend_java.knowledge.dto;

import com.devs2blu.backend_java.knowledge.domain.SourceView;
import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonProperty;
import java.time.LocalDate;
import java.util.UUID;

public record SourceResponse(
    @JsonProperty("source_id") UUID sourceId,
    @JsonProperty("source_version_id") UUID sourceVersionId,
    int version,
    String title,
    String type,
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd") LocalDate date,
    String visibility,
    boolean active,
    /** Status de indexacao da versao mais recente: pending, processing, completed ou failed. */
    String status,
    boolean current
) {
    public static SourceResponse from(SourceView v) {
        return new SourceResponse(
            v.sourceId(), v.versionId(), v.version(), v.title(), v.type(),
            v.date(), v.visibility(), v.active(), v.status(), v.current()
        );
    }
}
