package ml.foodi.api.cart.dto;

import java.util.List;

public record CartResponse(
    Long id,
    List<CartItemResponse> items,
    Long total,
    Integer itemCount,
    String currency,
    String restaurantName
) {}
