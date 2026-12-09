package com.devs2blu.backend_java.auth.dto.response;

import java.util.UUID;

public record DepartmentResponse(
		
    UUID id,
    String name,
    boolean active
    
) {}