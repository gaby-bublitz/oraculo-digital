package com.devs2blu.backend_java.auth.dto.response;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

import com.devs2blu.backend_java.auth.dto.MembershipSummaryDto;

public record UserResponse(
    UUID id,
    String name,
    String email,
    boolean active,
    OffsetDateTime createdAt,
    List<MembershipSummaryDto> memberships
) {}