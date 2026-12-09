package com.devs2blu.backend_java.auth.controller;

import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.devs2blu.backend_java.auth.dto.response.AuthorizedSourceResponse;
import com.devs2blu.backend_java.auth.service.InternalAccessService;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

@ExtendWith(MockitoExtension.class)
class InternalAccessControllerTest {

    @Mock
    private InternalAccessService internalAccessService;

    private MockMvc mockMvc;

    @BeforeEach
    void setUp() {
        InternalAccessController controller = new InternalAccessController(internalAccessService);
        mockMvc = MockMvcBuilders.standaloneSetup(controller).build();
    }

    @Test
    void getAuthorizedSourcesSerializesSnakeCaseFieldsAsExpectedByRag() throws Exception {
        UUID userId = UUID.randomUUID();
        UUID sourceId = UUID.randomUUID();
        UUID versionId = UUID.randomUUID();

        when(internalAccessService.listAuthorizedSources(userId)).thenReturn(
            List.of(new AuthorizedSourceResponse(sourceId, versionId))
        );

        mockMvc.perform(get("/internal/access/sources").param("user_id", userId.toString()))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$[0].source_id").value(sourceId.toString()))
            .andExpect(jsonPath("$[0].source_version_id").value(versionId.toString()));
    }

    @Test
    void getAuthorizedSourcesReturnsEmptyJsonArrayWhenNothingAuthorized() throws Exception {
        UUID userId = UUID.randomUUID();
        when(internalAccessService.listAuthorizedSources(userId)).thenReturn(List.of());

        mockMvc.perform(get("/internal/access/sources").param("user_id", userId.toString()))
            .andExpect(status().isOk())
            .andExpect(content().json("[]"));
    }

    @Test
    void getAuthorizedSourcesReturnsBadRequestWhenUserIdIsInvalidUuid() throws Exception {
        mockMvc.perform(get("/internal/access/sources").param("user_id", "nao-eh-uuid"))
            .andExpect(status().isBadRequest());
    }
}