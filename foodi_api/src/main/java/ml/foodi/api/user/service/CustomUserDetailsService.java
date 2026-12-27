package ml.foodi.api.user.service;

import ml.foodi.api.user.repository.UserRepository;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

@Service
public class CustomUserDetailsService implements UserDetailsService {

    private final UserRepository userRepository;

    public CustomUserDetailsService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @Override
    public UserDetails loadUserByUsername(String identifier)
        throws UsernameNotFoundException {

        return userRepository.findByEmailIgnoreCaseOrPhone(
                identifier.trim(),
                identifier.trim()
            )
            .orElseThrow(() ->
                new UsernameNotFoundException("Utilisateur introuvable")
            );
    }
}
