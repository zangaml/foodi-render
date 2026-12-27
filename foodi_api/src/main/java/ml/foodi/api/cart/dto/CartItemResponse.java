package ml.foodi.api.cart.dto;

public record CartItemResponse(
    Long id,
    Long menuItemId,
    String name,
    String imageUrl,
    Long unitPrice,
    Integer quantity,
    Long subtotal
) {}
