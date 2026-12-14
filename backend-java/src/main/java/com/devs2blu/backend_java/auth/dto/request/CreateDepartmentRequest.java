package com.devs2blu.backend_java.auth.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record CreateDepartmentRequest(
		
    @NotBlank @Size(max = 100) 
    String name
) {}