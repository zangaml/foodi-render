package ml.foodi.api.cart.repository;

import ml.foodi.api.cart.entity.Cart;
import ml.foodi.api.user.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface CartRepository extends JpaRepository<Cart, Long> {
    Optional<Cart> findByUser(User user);
}
