package com.devs2blu.backend_java.auth.dto.request;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;

public record LoginRequest(
		
    @NotBlank @Email 
    String email,
    
    @NotBlank 
    String password
    
) {}