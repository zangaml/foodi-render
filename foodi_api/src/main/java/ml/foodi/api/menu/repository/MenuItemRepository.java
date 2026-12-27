package ml.foodi.api.menu.repository;

import ml.foodi.api.menu.entity.MenuItem;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface MenuItemRepository extends JpaRepository<MenuItem, Long> {
    List<MenuItem> findByCategoryRestaurantIdAndAvailableTrue(Long restaurantId);
    List<MenuItem> findByCategoryIdAndAvailableTrue(Long categoryId);
    List<MenuItem> findByCategoryRestaurantIdAndNameContainingIgnoreCaseAndAvailableTrue(
        Long restaurantId, String name
    );
}
