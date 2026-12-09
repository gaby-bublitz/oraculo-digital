package com.devs2blu.backend_java.auth.security;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.Test;

class JwtServiceTest {

    private static final String SECRET = "chave-teste-segura-com-minimo-32-caracteres-1234";
    private static final String ISSUER = "oraculo-digital-auth";
    private static final String AUDIENCE = "oraculo-digital-services";

    @Test
    void generateAndParseTokenIncludesUserIdEmailRolesAndDepartments() {
        JwtService jwtService = new JwtService(SECRET, ISSUER, AUDIENCE, 3600000L);
        UUID userId = UUID.randomUUID();
        String email = "manda@email.com";
        List<String> roles = List.of("TECH_LEAD");
        List<String> departments = List.of("Engenharia");

        String token = jwtService.generateToken(userId, email, roles, departments);
        Claims claims = jwtService.parseAndValidate(token);

        assertThat(claims.getSubject()).isEqualTo(userId.toString());
        assertThat(claims.getIssuer()).isEqualTo(ISSUER);
        assertThat(claims.getAudience()).contains(AUDIENCE);
        assertThat(claims.get("email", String.class)).isEqualTo(email);
        assertThat(claims.get("roles", List.class)).containsExactly("TECH_LEAD");
        assertThat(claims.get("departments", List.class)).containsExactly("Engenharia");
        assertThat(jwtService.getExpirationSeconds()).isEqualTo(3600L);
    }

    @Test
    void parseAndValidateRejectsTamperedToken() {
        JwtService jwtService = new JwtService(SECRET, ISSUER, AUDIENCE, 3600000L);
        String token = jwtService.generateToken(
            UUID.randomUUID(),
            "manda@email.com",
            List.of("ADMIN"),
            List.of("Produto")
        );

        String tamperedToken = token.substring(0, token.length() - 4) + "XXXX";

        assertThatThrownBy(() -> jwtService.parseAndValidate(tamperedToken))
            .isInstanceOf(JwtException.class);
    }

    @Test
    void parseAndValidateRejectsExpiredToken() {
        JwtService expiredJwtService = new JwtService(SECRET, ISSUER, AUDIENCE, -1000L);
        String expiredToken = expiredJwtService.generateToken(
            UUID.randomUUID(),
            "manda@email.com",
            List.of("COLABORADOR"),
            List.of("Operacoes")
        );

        assertThatThrownBy(() -> expiredJwtService.parseAndValidate(expiredToken))
            .isInstanceOf(JwtException.class);
    }

    @Test
    void parseAndValidateRejectsTokenWithWrongAudience() {
        JwtService otherAudienceService = new JwtService(SECRET, ISSUER, "outro-servico", 3600000L);
        JwtService expectedService = new JwtService(SECRET, ISSUER, AUDIENCE, 3600000L);

        String token = otherAudienceService.generateToken(
            UUID.randomUUID(),
            "manda@email.com",
            List.of("ADMIN"),
            List.of("Engenharia")
        );

        assertThatThrownBy(() -> expectedService.parseAndValidate(token))
            .isInstanceOf(JwtException.class);
    }
}