package ml.foodi.api.menu.dto;

import ml.foodi.api.menu.entity.Category;

public record CategoryResponse(
    Long id,
    String name,
    String description,
    String imageUrl,
    boolean active,
    Long restaurantId
) {
    public static CategoryResponse from(Category c) {
        return new CategoryResponse(
            c.getId(),
            c.getName(),
            c.getDescription(),
            c.getImageUrl(),
            c.isActive(),
            c.getRestaurant().getId()
        );
    }
}
