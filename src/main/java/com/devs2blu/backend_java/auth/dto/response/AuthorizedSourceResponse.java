package com.devs2blu.backend_java.auth.dto.response;

import com.fasterxml.jackson.annotation.JsonProperty;
import java.util.UUID;

public record AuthorizedSourceResponse(
		
    @JsonProperty("source_id") 
    UUID sourceId,
    
    @JsonProperty("source_version_id") 
    UUID sourceVersionId
    
) {}