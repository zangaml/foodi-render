package ml.foodi.api.order.repository;

import ml.foodi.api.order.entity.FoodOrder;
import ml.foodi.api.user.entity.User;
import ml.foodi.api.restaurant.entity.Restaurant;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface OrderRepository extends JpaRepository<FoodOrder, Long> {

    List<FoodOrder> findByUserOrderByCreatedAtDesc(User user);

    List<FoodOrder> findByRestaurantOrderByCreatedAtDesc(Restaurant restaurant);

    Optional<FoodOrder> findByIdAndUser(Long id, User user);
}
