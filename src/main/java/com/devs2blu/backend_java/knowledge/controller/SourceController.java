package com.devs2blu.backend_java.knowledge.controller;

import com.devs2blu.backend_java.knowledge.domain.AclEntry;
import com.devs2blu.backend_java.knowledge.domain.NewSource;
import com.devs2blu.backend_java.knowledge.dto.SourceResponse;
import com.devs2blu.backend_java.knowledge.service.SourceService;
import java.io.IOException;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/api/sources")
public class SourceController {

    private final SourceService sourceService;

    public SourceController(SourceService sourceService) {
        this.sourceService = sourceService;
    }

    /**
     * Importa documento, conversa de WhatsApp ou e-mail. Restrito a ADMIN e TECH_LEAD (suposicao do MVP:
     * confirmar em REGRAS_DE_NEGOCIO). Regras de acesso: repetir o campo "acl" no formato departmentId:roleId.
     */
    @PostMapping(value = "/upload", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @PreAuthorize("hasAnyRole('ADMIN','TECH_LEAD')")
    public ResponseEntity<SourceResponse> upload(
        Authentication authentication,
        @RequestParam("file") MultipartFile file,
        @RequestParam("title") String title,
        @RequestParam("source_type") String sourceType,
        @RequestParam("source_date") @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate sourceDate,
        @RequestParam(name = "visibility", defaultValue = "internal") String visibility,
        @RequestParam(name = "department_id", required = false) UUID departmentId,
        @RequestParam(name = "acl", required = false) List<String> acl
    ) throws IOException {
        List<AclEntry> entries = acl == null ? List.of() : acl.stream().map(AclEntry::parse).toList();
        NewSource meta = new NewSource(title, sourceType, sourceDate, visibility, departmentId, entries);
        SourceResponse created = sourceService.upload(
            userId(authentication), meta, file.getOriginalFilename(), file.getBytes());
        return ResponseEntity.status(HttpStatus.CREATED).body(created);
    }

    /** Fontes do usuario e as autorizadas para ele, com status de indexacao. */
    @GetMapping
    public ResponseEntity<List<SourceResponse>> list(Authentication authentication) {
        return ResponseEntity.ok(sourceService.list(userId(authentication), isAdmin(authentication)));
    }

    /** Reenvia a versao mais recente para indexacao (apos falha ou RAG desabilitado). */
    @PostMapping("/{id}/reindex")
    @PreAuthorize("hasAnyRole('ADMIN','TECH_LEAD')")
    public ResponseEntity<SourceResponse> reindex(Authentication authentication, @PathVariable UUID id) {
        return ResponseEntity.ok(sourceService.reindex(userId(authentication), isAdmin(authentication), id));
    }

    /** Desativa a fonte: deixa de aparecer nas consultas. */
    @PostMapping("/{id}/deactivate")
    @PreAuthorize("hasAnyRole('ADMIN','TECH_LEAD')")
    public ResponseEntity<Void> deactivate(Authentication authentication, @PathVariable UUID id) {
        sourceService.deactivate(userId(authentication), isAdmin(authentication), id);
        return ResponseEntity.noContent().build();
    }

    static UUID userId(Authentication authentication) {
        return UUID.fromString(authentication.getName());
    }

    static boolean isAdmin(Authentication authentication) {
        return authentication.getAuthorities().stream().anyMatch(a -> "ROLE_ADMIN".equals(a.getAuthority()));
    }
}
