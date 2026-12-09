package com.devs2blu.backend_java.auth.controller;

import com.devs2blu.backend_java.auth.dto.response.AuthorizedSourceResponse;
import com.devs2blu.backend_java.auth.service.InternalAccessService;
import java.util.List;
import java.util.UUID;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/internal/access")
public class InternalAccessController {

    private final InternalAccessService internalAccessService;

    public InternalAccessController(InternalAccessService internalAccessService) {
        this.internalAccessService = internalAccessService;
    }

    @GetMapping("/sources")
    public ResponseEntity<List<AuthorizedSourceResponse>> getAuthorizedSources(
        @RequestParam("user_id") UUID userId
    ) {
        return ResponseEntity.ok(internalAccessService.listAuthorizedSources(userId));
    }
}