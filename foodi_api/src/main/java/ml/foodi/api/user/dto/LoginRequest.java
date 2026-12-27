package ml.foodi.api.user.dto;

import jakarta.validation.constraints.NotBlank;

public record LoginRequest(
    @NotBlank(message = "Email ou téléphone obligatoire")
    String identifier,

    @NotBlank(message = "Mot de passe obligatoire")
    String password
) {}
