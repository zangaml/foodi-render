package ml.foodi.api.order.dto;

import ml.foodi.api.order.entity.OrderStatus;
import java.time.LocalDateTime;
import java.util.List;

public record OrderResponse(
    Long id,
    Long restaurantId,
    String restaurantName,
    List<OrderItemResponse> items,
    Long subtotal,
    Long deliveryFee,
    Long totalAmount,
    String currency,
    OrderStatus status,
    String deliveryAddress,
    String deliveryPhone,
    String notes,
    LocalDateTime createdAt,
    String deliveryMode,
    String paymentMethod,
    String paymentStatus
) {}
