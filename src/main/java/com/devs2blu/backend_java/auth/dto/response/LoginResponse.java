package com.devs2blu.backend_java.auth.dto.response;

public record LoginResponse(
		
    String accessToken,
    String tokenType,
    long expiresInSeconds,
    UserResponse user
    
) {}