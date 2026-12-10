package com.devs2blu.backend_java.auth.dto.response;

import com.fasterxml.jackson.annotation.JsonProperty;
import com.fasterxml.jackson.annotation.JsonFormat;
import java.time.LocalDate;
import java.util.UUID;

public record AuthorizedSourceResponse(
    @JsonProperty("source_id")
    UUID sourceId,

    @JsonProperty("source_version_id")
    UUID sourceVersionId,

    String type,
    String title,

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd")
    LocalDate date
) {}
