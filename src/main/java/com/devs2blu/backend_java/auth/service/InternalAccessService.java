package com.devs2blu.backend_java.auth.service;

import com.devs2blu.backend_java.auth.dto.response.AuthorizedSourceResponse;
import com.devs2blu.backend_java.auth.repository.MembershipRepository;
import com.devs2blu.backend_java.auth.repository.UserRepository;
import java.util.List;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class InternalAccessService {

    private final UserRepository userRepository;
    private final MembershipRepository membershipRepository;

    public InternalAccessService(
        UserRepository userRepository,
        MembershipRepository membershipRepository
    ) {
        this.userRepository = userRepository;
        this.membershipRepository = membershipRepository;
    }

    @Transactional(readOnly = true)
    public List<AuthorizedSourceResponse> listAuthorizedSources(UUID userId) {
        boolean isUserActive = userRepository.findById(userId)
            .map(u -> Boolean.TRUE.equals(u.getActive()))
            .orElse(false);

        if (!isUserActive) {
            return List.of();
        }

        return membershipRepository.findAuthorizedSourcesByUserId(userId).stream()
            .map(p -> new AuthorizedSourceResponse(
                p.getSourceId(),
                p.getSourceVersionId(),
                p.getType(),
                p.getTitle(),
                p.getDate()
            ))
            .toList();
    }
}