package ml.foodi.api.user.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record RegisterRequest(

    @NotBlank(message = "Le nom est obligatoire")
    @Size(max = 100)
    String fullName,

    @NotBlank(message = "Le téléphone est obligatoire")
    @Size(min = 8, max = 30)
    String phone,

    @NotBlank(message = "L'adresse email est obligatoire")
    @Email(message = "Adresse email invalide")
    @Size(max = 150)
    String email,

    @NotBlank(message = "Le mot de passe est obligatoire")
    @Size(min = 8, max = 100,
          message = "Le mot de passe doit contenir au moins 8 caractères")
    String password
) {}
