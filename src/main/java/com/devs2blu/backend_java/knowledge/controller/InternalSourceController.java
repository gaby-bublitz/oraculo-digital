package com.devs2blu.backend_java.knowledge.controller;

import com.devs2blu.backend_java.knowledge.dto.SourceMetadataResponse;
import com.devs2blu.backend_java.knowledge.service.SourceMetadataService;
import java.util.UUID;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/internal/sources")
@ConditionalOnProperty(
    name = "knowledge.metadata.enabled",
    havingValue = "true"
)
@PreAuthorize("hasRole('INTERNAL_SERVICE')")
public class InternalSourceController {

    private final SourceMetadataService service;

    public InternalSourceController(
        SourceMetadataService service
    ) {
        this.service = service;
    }

    @GetMapping("/{source_id}/versions/{source_version_id}")
    public ResponseEntity<SourceMetadataResponse> getMetadata(
        @PathVariable("source_id") UUID sourceId,
        @PathVariable("source_version_id") UUID versionId
    ) {
        return ResponseEntity.of(
            service.findMetadata(sourceId, versionId)
        );
    }
}
