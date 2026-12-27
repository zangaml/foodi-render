package ml.foodi.api.restaurant.dto;

import ml.foodi.api.restaurant.entity.Restaurant;
import java.time.LocalDateTime;

public record RestaurantResponse(
    Long id,
    String name,
    String description,
    String category,
    String city,
    String address,
    String phone,
    String imageUrl,
    Double latitude,
    Double longitude,
    boolean active,
    Long ownerId,
    LocalDateTime createdAt
) {
    public static RestaurantResponse from(Restaurant r) {
        return new RestaurantResponse(
            r.getId(),
            r.getName(),
            r.getDescription(),
            r.getCategory(),
            r.getCity(),
            r.getAddress(),
            r.getPhone(),
            r.getImageUrl(),
            r.getLatitude(),
            r.getLongitude(),
            r.isActive(),
            r.getOwner().getId(),
            r.getCreatedAt()
        );
    }
}
