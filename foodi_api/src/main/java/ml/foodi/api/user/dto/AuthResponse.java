package ml.foodi.api.user.dto;

import ml.foodi.api.user.entity.User;

import java.time.LocalDateTime;

public record AuthResponse(
    String token,
    String tokenType,
    long expiresIn,
    Long id,
    String fullName,
    String email,
    String phone,
    String role,
    LocalDateTime createdAt
) {
    public static AuthResponse from(
        String token,
        long expiresIn,
        User user
    ) {
        return new AuthResponse(
            token,
            "Bearer",
            expiresIn,
            user.getId(),
            user.getFullName(),
            user.getEmail(),
            user.getPhone(),
            user.getRole().name(),
            user.getCreatedAt()
        );
    }
}
