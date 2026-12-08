package com.devs2blu.backend_java.auth.dto;

import java.util.UUID;

public record MembershipSummaryDto(
    UUID departmentId,
    String departmentName,
    UUID roleId,
    String roleName
    
) {}