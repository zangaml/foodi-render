package ml.foodi.api.user.service;

import ml.foodi.api.config.JwtService;
import ml.foodi.api.user.dto.AuthResponse;
import ml.foodi.api.user.dto.LoginRequest;
import ml.foodi.api.user.dto.RegisterRequest;
import ml.foodi.api.user.entity.User;
import ml.foodi.api.user.entity.UserRole;
import ml.foodi.api.user.repository.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

@Service
public class AuthService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;
    private final JwtService jwtService;

    public AuthService(
        UserRepository userRepository,
        PasswordEncoder passwordEncoder,
        AuthenticationManager authenticationManager,
        JwtService jwtService
    ) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.authenticationManager = authenticationManager;
        this.jwtService = jwtService;
    }

    public AuthResponse register(RegisterRequest request) {

        String email = request.email().trim().toLowerCase();
        String phone = request.phone().trim();

        if (userRepository.existsByEmailIgnoreCase(email)) {
            throw new ResponseStatusException(
                HttpStatus.CONFLICT,
                "Cette adresse email est déjà utilisée"
            );
        }

        if (userRepository.existsByPhone(phone)) {
            throw new ResponseStatusException(
                HttpStatus.CONFLICT,
                "Ce numéro de téléphone est déjà utilisé"
            );
        }

        User user = new User();
        user.setFullName(request.fullName().trim());
        user.setEmail(email);
        user.setPhone(phone);
        user.setPassword(passwordEncoder.encode(request.password()));

        // L'inscription publique crée uniquement des clients.
        user.setRole(UserRole.CLIENT);
        user.setEnabled(true);

        User savedUser = userRepository.save(user);

        String token = jwtService.generateToken(savedUser);

        return AuthResponse.from(
            token,
            jwtService.getExpiration(),
            savedUser
        );
    }

    public AuthResponse login(LoginRequest request) {

        String identifier = request.identifier().trim();

        authenticationManager.authenticate(
            new UsernamePasswordAuthenticationToken(
                identifier,
                request.password()
            )
        );

        User user = userRepository
            .findByEmailIgnoreCaseOrPhone(identifier, identifier)
            .orElseThrow(() -> new ResponseStatusException(
                HttpStatus.UNAUTHORIZED,
                "Identifiants invalides"
            ));

        String token = jwtService.generateToken(user);

        return AuthResponse.from(
            token,
            jwtService.getExpiration(),
            user
        );
    }
}
