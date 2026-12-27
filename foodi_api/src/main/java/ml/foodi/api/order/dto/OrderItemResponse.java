package ml.foodi.api.order.dto;

public record OrderItemResponse(
    Long id,
    Long menuItemId,
    String name,
    Long unitPrice,
    Integer quantity,
    Long subtotal
) {}
