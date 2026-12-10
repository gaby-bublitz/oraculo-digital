package com.devs2blu.backend_java.auth.security;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;

import jakarta.servlet.FilterChain;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpHeaders;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.security.core.context.SecurityContextHolder;

class InternalServiceAuthFilterTest {

    @AfterEach
    void clearSecurityContext() {
        SecurityContextHolder.clearContext();
    }

    @Test
    void ignoresNonInternalPaths() throws Exception {
        InternalServiceAuthFilter filter = new InternalServiceAuthFilter("rag-to-java-token");
        MockHttpServletRequest request = new MockHttpServletRequest("GET", "/api/users/me");
        MockHttpServletResponse response = new MockHttpServletResponse();
        FilterChain chain = mock(FilterChain.class);

        filter.doFilter(request, response, chain);

        verify(chain).doFilter(request, response);
        assertThat(SecurityContextHolder.getContext().getAuthentication()).isNull();
    }

    @Test
    void rejectsInternalRequestWhenHeaderIsMissingOrInvalid() throws Exception {
        InternalServiceAuthFilter filter = new InternalServiceAuthFilter("rag-to-java-token");
        MockHttpServletRequest request = new MockHttpServletRequest("GET", "/internal/access/sources");
        request.addHeader(InternalServiceAuthFilter.SERVICE_TOKEN_HEADER, "token-invalido");
        MockHttpServletResponse response = new MockHttpServletResponse();
        FilterChain chain = mock(FilterChain.class);

        filter.doFilter(request, response, chain);

        assertThat(response.getStatus()).isEqualTo(401);
        assertThat(SecurityContextHolder.getContext().getAuthentication()).isNull();
        verify(chain, never()).doFilter(request, response);
    }

    @Test
    void failsClosedWhenExpectedTokenIsBlank() throws Exception {
        InternalServiceAuthFilter filter = new InternalServiceAuthFilter("");
        MockHttpServletRequest request = new MockHttpServletRequest("GET", "/internal/access/sources");
        request.addHeader(InternalServiceAuthFilter.SERVICE_TOKEN_HEADER, "qualquer-token");
        MockHttpServletResponse response = new MockHttpServletResponse();
        FilterChain chain = mock(FilterChain.class);

        filter.doFilter(request, response, chain);

        assertThat(response.getStatus()).isEqualTo(401);
        verify(chain, never()).doFilter(request, response);
    }

    @Test
    void authenticatesInternalServiceWhenTokenMatches() throws Exception {
        InternalServiceAuthFilter filter = new InternalServiceAuthFilter("rag-to-java-token");
        MockHttpServletRequest request = new MockHttpServletRequest("GET", "/internal/access/sources");
        request.addHeader(InternalServiceAuthFilter.SERVICE_TOKEN_HEADER, "rag-to-java-token");
        MockHttpServletResponse response = new MockHttpServletResponse();
        FilterChain chain = mock(FilterChain.class);

        filter.doFilter(request, response, chain);

        verify(chain).doFilter(request, response);
        assertThat(SecurityContextHolder.getContext().getAuthentication()).isNotNull();
        assertThat(SecurityContextHolder.getContext().getAuthentication().getAuthorities())
            .extracting("authority")
            .containsExactly("ROLE_INTERNAL_SERVICE");
    }

    @Test
    void preservesInternalServiceAuthWhenJwtHeaderIsAlsoPresent() throws Exception {
        JwtService jwtService = new JwtService(
            "chave-teste-com-pelo-menos-32-caracteres-1234",
            "oraculo-digital-auth",
            "oraculo-digital-services",
            3600000L
        );
        JwtAuthenticationFilter jwtFilter = new JwtAuthenticationFilter(jwtService);
        InternalServiceAuthFilter internalFilter = new InternalServiceAuthFilter("rag-to-java-token");

        String validJwt = jwtService.generateToken(
            UUID.randomUUID(),
            "operacoes@oraculodigital.local",
            List.of("COLABORADOR"),
            List.of("Operacoes")
        );

        MockHttpServletRequest request = new MockHttpServletRequest("GET", "/internal/access/sources");
        request.addHeader(HttpHeaders.AUTHORIZATION, "Bearer " + validJwt);
        request.addHeader(InternalServiceAuthFilter.SERVICE_TOKEN_HEADER, "rag-to-java-token");
        MockHttpServletResponse response = new MockHttpServletResponse();
        FilterChain chain = mock(FilterChain.class);

        // Executa os dois filtros na mesma ordem da SecurityFilterChain
        jwtFilter.doFilter(request, response, (req, res) ->
            internalFilter.doFilter(req, res, chain)
        );

        verify(chain).doFilter(request, response);
        assertThat(response.getStatus()).isEqualTo(200);
        assertThat(SecurityContextHolder.getContext().getAuthentication()).isNotNull();
        assertThat(SecurityContextHolder.getContext().getAuthentication().getPrincipal())
            .isEqualTo("rag-service");
        assertThat(SecurityContextHolder.getContext().getAuthentication().getAuthorities())
            .extracting("authority")
            .containsExactly("ROLE_INTERNAL_SERVICE");
    }
}