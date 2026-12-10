package com.devs2blu.backend_java.auth.controller;

import com.devs2blu.backend_java.auth.dto.response.AuthorizedSourceResponse;
import com.devs2blu.backend_java.auth.security.JwtService;
import com.devs2blu.backend_java.auth.service.InternalAccessService;
import io.jsonwebtoken.JwtException;
import java.util.List;
import java.util.UUID;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/internal/access")
@PreAuthorize("hasRole('INTERNAL_SERVICE')")
public class InternalAccessController {

    private final InternalAccessService internalAccessService;
    private final JwtService jwtService;

    public InternalAccessController(
        InternalAccessService internalAccessService,
        JwtService jwtService
    ) {
        this.internalAccessService = internalAccessService;
        this.jwtService = jwtService;
    }

    @GetMapping("/sources")
    public ResponseEntity<List<AuthorizedSourceResponse>> getAuthorizedSources(
        @RequestHeader(
            value = HttpHeaders.AUTHORIZATION,
            required = false
        ) String authorization
    ) {
        UUID userId = resolveUserId(authorization);

        return ResponseEntity.ok(
            internalAccessService.listAuthorizedSources(userId)
        );
    }

    private UUID resolveUserId(String authorization) {
        if (authorization == null
                || !authorization.startsWith("Bearer ")) {
            throw new ResponseStatusException(
                HttpStatus.UNAUTHORIZED
            );
        }

        try {
            var claims = jwtService.parseAndValidate(
                authorization.substring(7)
            );

            if (claims.getSubject() == null
                    || claims.getExpiration() == null) {
                throw new IllegalArgumentException("Invalid claims");
            }

            return UUID.fromString(claims.getSubject());

        } catch (JwtException | IllegalArgumentException ex) {
            throw new ResponseStatusException(
                HttpStatus.UNAUTHORIZED
            );
        }
    }
}
