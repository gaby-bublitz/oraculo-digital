package com.devs2blu.backend_java.knowledge.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import java.util.UUID;

public record SourceMetadataResponse(
    @JsonProperty("source_id")
    UUID sourceId,

    @JsonProperty("source_version_id")
    UUID sourceVersionId,

    @JsonProperty("object_key")
    String objectKey,

    @JsonProperty("content_hash")
    String contentHash,

    @JsonProperty("media_type")
    String mediaType
) {}
