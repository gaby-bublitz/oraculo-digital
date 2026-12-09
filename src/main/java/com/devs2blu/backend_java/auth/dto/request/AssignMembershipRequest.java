package com.devs2blu.backend_java.auth.dto.request;

import jakarta.validation.constraints.NotNull;
import java.util.UUID;

public record AssignMembershipRequest (
		
    @NotNull 
    UUID departmentId,
    
    @NotNull 
    UUID roleId
) {}