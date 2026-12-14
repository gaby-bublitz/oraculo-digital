package com.devs2blu.backend_java.auth.dto.response;

import java.util.UUID;

public record RoleResponse (
		
    UUID id,
    String name,
    String description
    
) {}