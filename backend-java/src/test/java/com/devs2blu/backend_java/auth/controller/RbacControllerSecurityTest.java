package com.devs2blu.backend_java.auth.controller;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.devs2blu.backend_java.auth.dto.response.DepartmentResponse;
import com.devs2blu.backend_java.auth.dto.response.RoleResponse;
import com.devs2blu.backend_java.auth.dto.response.UserResponse;
import com.devs2blu.backend_java.auth.security.InternalServiceAuthFilter;
import com.devs2blu.backend_java.auth.security.JwtAuthenticationFilter;
import com.devs2blu.backend_java.auth.security.JwtService;
import com.devs2blu.backend_java.auth.service.RbacService;
import com.devs2blu.backend_java.shared.config.SecurityConfig;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Import;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockServletContext;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.context.support.AnnotationConfigWebApplicationContext;
import org.springframework.web.servlet.config.annotation.EnableWebMvc;

class RbacControllerSecurityTest {

    private AnnotationConfigWebApplicationContext context;
    private MockMvc mockMvc;
    private JwtService jwtService;
    private RbacService rbacService;

    @BeforeEach
    void setUp() {
        context = new AnnotationConfigWebApplicationContext();
        context.setServletContext(new MockServletContext());
        context.register(TestContext.class);
        context.refresh();

        mockMvc = MockMvcBuilders.webAppContextSetup(context)
            .apply(springSecurity())
            .build();
        jwtService = context.getBean(JwtService.class);
        rbacService = context.getBean(RbacService.class);
    }

    @AfterEach
    void tearDown() {
        context.close();
    }

    @Test
    void nonAdminCanReadCatalogsButCannotModifyDepartmentsOrMemberships() throws Exception {
        String userToken = jwtService.generateToken(
            UUID.randomUUID(),
            "techlead@email.com",
            List.of("TECH_LEAD"),
            List.of("Engenharia")
        );

        when(rbacService.listActiveDepartments()).thenReturn(
            List.of(new DepartmentResponse(UUID.randomUUID(), "Engenharia", true))
        );
        when(rbacService.listRoles()).thenReturn(
            List.of(new RoleResponse(UUID.randomUUID(), "TECH_LEAD", "Lider tecnico"))
        );

        mockMvc.perform(get("/api/departments").header(HttpHeaders.AUTHORIZATION, "Bearer " + userToken))
            .andExpect(status().isOk());

        mockMvc.perform(get("/api/roles").header(HttpHeaders.AUTHORIZATION, "Bearer " + userToken))
            .andExpect(status().isOk());

        mockMvc.perform(post("/api/departments")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + userToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"name\":\"Financeiro\"}"))
            .andExpect(status().isForbidden());

        mockMvc.perform(post("/api/users/{userId}/memberships", UUID.randomUUID())
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + userToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"departmentId\":\"" + UUID.randomUUID() + "\",\"roleId\":\"" + UUID.randomUUID() + "\"}"))
            .andExpect(status().isForbidden());

        mockMvc.perform(delete("/api/users/{userId}/memberships/{mId}", UUID.randomUUID(), UUID.randomUUID())
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + userToken))
            .andExpect(status().isForbidden());
    }

    @Test
    void adminCanCreateDepartmentAndManageMemberships() throws Exception {
        UUID userId = UUID.randomUUID();
        UUID membershipId = UUID.randomUUID();
        String adminToken = jwtService.generateToken(
            UUID.randomUUID(),
            "admin@email.com",
            List.of("ADMIN"),
            List.of("Engenharia")
        );

        when(rbacService.createDepartment(any())).thenReturn(
            new DepartmentResponse(UUID.randomUUID(), "Financeiro", true)
        );
        when(rbacService.assignMembership(eq(userId), any())).thenReturn(
            new UserResponse(userId, "Gaby", "gaby@email.com", true, OffsetDateTime.now(), List.of())
        );

        mockMvc.perform(post("/api/departments")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + adminToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"name\":\"Financeiro\"}"))
            .andExpect(status().isCreated());

        mockMvc.perform(post("/api/users/{userId}/memberships", userId)
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + adminToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"departmentId\":\"" + UUID.randomUUID() + "\",\"roleId\":\"" + UUID.randomUUID() + "\"}"))
            .andExpect(status().isCreated());

        mockMvc.perform(delete("/api/users/{userId}/memberships/{mId}", userId, membershipId)
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + adminToken))
            .andExpect(status().isNoContent());
    }

    @Configuration
    @EnableWebMvc
    @Import(SecurityConfig.class)
    static class TestContext {

        @Bean
        JwtService jwtService() {
            return new JwtService(
                "chave-teste-com-pelo-menos-32-caracteres-1234",
                "oraculo-digital-auth",
                "oraculo-digital-services",
                3600000L
            );
        }

        @Bean
        JwtAuthenticationFilter jwtAuthenticationFilter(JwtService jwtService) {
            return new JwtAuthenticationFilter(jwtService);
        }

        @Bean
        InternalServiceAuthFilter internalServiceAuthFilter() {
            return new InternalServiceAuthFilter("rag-to-java-test-token");
        }

        @Bean
        RbacService rbacService() {
            return mock(RbacService.class);
        }

        @Bean
        RbacController rbacController(RbacService rbacService) {
            return new RbacController(rbacService);
        }
    }
}