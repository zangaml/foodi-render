package ml.foodi.api.user.controller;

import jakarta.validation.Valid;
import ml.foodi.api.config.JwtService;
import ml.foodi.api.user.dto.AuthResponse;
import ml.foodi.api.user.dto.LoginRequest;
import ml.foodi.api.user.dto.RegisterRequest;
import ml.foodi.api.user.dto.UserResponse;
import ml.foodi.api.user.entity.User;
import ml.foodi.api.user.repository.UserRepository;
import ml.foodi.api.user.service.AuthService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/auth")
public class AuthController {

    private final AuthService authService;
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    public AuthController(AuthService authService, UserRepository userRepository,
                          PasswordEncoder passwordEncoder, JwtService jwtService) {
        this.authService = authService;
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
    }

    @PostMapping("/register")
    public ResponseEntity<AuthResponse> register(
        @Valid @RequestBody RegisterRequest request
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
            .body(authService.register(request));
    }

    @PostMapping("/login")
    public ResponseEntity<AuthResponse> login(
        @Valid @RequestBody LoginRequest request
    ) {
        return ResponseEntity.ok(authService.login(request));
    }

    @GetMapping("/me")
    public ResponseEntity<UserResponse> me(Authentication authentication) {
        User user = (User) authentication.getPrincipal();
        return ResponseEntity.ok(UserResponse.from(user));
    }

    @PutMapping("/me")
    public ResponseEntity<UserResponse> updateMe(Authentication authentication,
                                                 @RequestBody Map<String, String> body) {
        User user = userRepository.findByEmailIgnoreCase(authentication.getName())
            .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Utilisateur introuvable"));
        if (body.get("fullName") != null && !body.get("fullName").isBlank()) user.setFullName(body.get("fullName").trim());
        if (body.get("phone") != null && !body.get("phone").isBlank()) user.setPhone(body.get("phone").trim());
        if (body.get("email") != null && !body.get("email").isBlank()) user.setEmail(body.get("email").trim().toLowerCase());
        return ResponseEntity.ok(UserResponse.from(userRepository.save(user)));
    }

    @PatchMapping("/me/password")
    public ResponseEntity<Map<String, String>> changePassword(Authentication authentication,
                                                              @RequestBody Map<String, String> body) {
        User user = userRepository.findByEmailIgnoreCase(authentication.getName())
            .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Utilisateur introuvable"));
        String current = body.getOrDefault("currentPassword", "");
        String next = body.getOrDefault("newPassword", "");
        if (!passwordEncoder.matches(current, user.getPassword())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Mot de passe actuel incorrect");
        }
        if (next.length() < 6) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Le nouveau mot de passe est trop court");
        }
        user.setPassword(passwordEncoder.encode(next));
        userRepository.save(user);
        String token = jwtService.generateToken(user);
        return ResponseEntity.ok(Map.of("token", token));
    }

    @PostMapping("/logout")
    public ResponseEntity<Void> logout() {
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/forgot-password")
    public ResponseEntity<Map<String, String>> forgotPassword(@RequestBody Map<String, String> body) {
        // Stub: en production, envoyer un code par SMS/email.
        return ResponseEntity.ok(Map.of("message", "Si le compte existe, un code a été envoyé."));
    }

    @PostMapping("/reset-password")
    public ResponseEntity<Map<String, String>> resetPassword(@RequestBody Map<String, String> body) {
        // Stub: reset non configuré (pas de service SMS/email).
        throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
            "Réinitialisation non disponible pour le moment. Contactez le support.");
    }
}
