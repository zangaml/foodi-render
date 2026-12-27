package ml.foodi.api.menu.dto;

import ml.foodi.api.menu.entity.MenuItem;

public record MenuItemResponse(
    Long id,
    String name,
    String description,
    Integer price,
    String currency,
    String imageUrl,
    boolean available,
    Long categoryId,
    String categoryName,
    Long restaurantId,
    String restaurantName
) {
    public static MenuItemResponse from(MenuItem item) {
        return new MenuItemResponse(
            item.getId(),
            item.getName(),
            item.getDescription(),
            item.getPrice(),
            "XOF",
            item.getImageUrl(),
            item.isAvailable(),
            item.getCategory().getId(),
            item.getCategory().getName(),
            item.getCategory().getRestaurant().getId(),
            item.getCategory().getRestaurant().getName()
        );
    }
}
