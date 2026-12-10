package com.devs2blu.backend_java.auth.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

import com.devs2blu.backend_java.auth.domain.User;
import com.devs2blu.backend_java.auth.dto.response.AuthorizedSourceResponse;
import com.devs2blu.backend_java.auth.repository.MembershipRepository;
import com.devs2blu.backend_java.auth.repository.MembershipRepository.AuthorizedSourceProjection;
import com.devs2blu.backend_java.auth.repository.UserRepository;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class InternalAccessServiceTest {

    @Mock
    private UserRepository userRepository;

    @Mock
    private MembershipRepository membershipRepository;

    private InternalAccessService internalAccessService;

    @BeforeEach
    void setUp() {
        internalAccessService = new InternalAccessService(userRepository, membershipRepository);
    }

    @Test
    void listAuthorizedSourcesReturnsMappedSourcesWhenUserIsActive() {
        UUID userId = UUID.randomUUID();
        UUID sourceId1 = UUID.randomUUID();
        UUID versionId1 = UUID.randomUUID();
        UUID sourceId2 = UUID.randomUUID();
        UUID versionId2 = UUID.randomUUID();

        User activeUser = User.builder().id(userId).email("gaby@email.com").active(true).build();
        AuthorizedSourceProjection proj1 = mockProjection(sourceId1, versionId1);
        AuthorizedSourceProjection proj2 = mockProjection(sourceId2, versionId2);

        when(userRepository.findById(userId)).thenReturn(Optional.of(activeUser));
        when(membershipRepository.findAuthorizedSourcesByUserId(userId)).thenReturn(List.of(proj1, proj2));

        List<AuthorizedSourceResponse> result = internalAccessService.listAuthorizedSources(userId);

        assertThat(result).containsExactly(
            new AuthorizedSourceResponse(
                sourceId1, versionId1,
                "document", "Procedimento de teste",
                LocalDate.of(2026, 12, 9)
            ),
            new AuthorizedSourceResponse(
                sourceId2, versionId2,
                "document", "Procedimento de teste",
                LocalDate.of(2026, 12, 9)
            )
        );
        verify(membershipRepository).findAuthorizedSourcesByUserId(userId);
    }

    @Test
    void listAuthorizedSourcesReturnsEmptyListWhenUserHasNoPermittedSources() {
        UUID userId = UUID.randomUUID();
        User activeUser = User.builder().id(userId).email("colaborador@email.com").active(true).build();

        when(userRepository.findById(userId)).thenReturn(Optional.of(activeUser));
        when(membershipRepository.findAuthorizedSourcesByUserId(userId)).thenReturn(List.of());

        List<AuthorizedSourceResponse> result = internalAccessService.listAuthorizedSources(userId);

        assertThat(result).isEmpty();
    }

    @Test
    void listAuthorizedSourcesReturnsEmptyListWithoutQueryingWhenUserIsInactive() {
        UUID userId = UUID.randomUUID();
        User inactiveUser = User.builder().id(userId).email("inativo@email.com").active(false).build();

        when(userRepository.findById(userId)).thenReturn(Optional.of(inactiveUser));

        List<AuthorizedSourceResponse> result = internalAccessService.listAuthorizedSources(userId);

        assertThat(result).isEmpty();
        verifyNoInteractions(membershipRepository);
    }

    @Test
    void listAuthorizedSourcesReturnsEmptyListWithoutQueryingWhenUserDoesNotExist() {
        UUID userId = UUID.randomUUID();
        when(userRepository.findById(userId)).thenReturn(Optional.empty());

        List<AuthorizedSourceResponse> result = internalAccessService.listAuthorizedSources(userId);

        assertThat(result).isEmpty();
        verifyNoInteractions(membershipRepository);
    }

    private AuthorizedSourceProjection mockProjection(UUID sourceId, UUID versionId) {
        AuthorizedSourceProjection projection = mock(AuthorizedSourceProjection.class);
        when(projection.getSourceId()).thenReturn(sourceId);
        when(projection.getSourceVersionId()).thenReturn(versionId);
        when(projection.getType()).thenReturn("document");
        when(projection.getTitle()).thenReturn("Procedimento de teste");
        when(projection.getDate()).thenReturn(LocalDate.of(2026, 12, 9));
        return projection;
    }
}