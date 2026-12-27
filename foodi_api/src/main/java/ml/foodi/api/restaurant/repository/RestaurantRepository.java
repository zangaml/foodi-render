package ml.foodi.api.restaurant.repository;

import ml.foodi.api.restaurant.entity.Restaurant;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import java.util.List;

public interface RestaurantRepository
    extends JpaRepository<Restaurant, Long>,
            JpaSpecificationExecutor<Restaurant> {

    List<Restaurant> findByActiveTrueOrderByCreatedAtDesc();

    List<Restaurant> findByOwnerId(Long ownerId);

    List<Restaurant> findByNameContainingIgnoreCaseAndActiveTrue(String name);

    List<Restaurant> findByCityIgnoreCaseAndActiveTrue(String city);

    List<Restaurant> findByCategoryIgnoreCaseAndActiveTrue(String category);
}
