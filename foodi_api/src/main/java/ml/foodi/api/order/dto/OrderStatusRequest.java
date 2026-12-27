package ml.foodi.api.order.dto;

import jakarta.validation.constraints.NotNull;
import ml.foodi.api.order.entity.OrderStatus;

public record OrderStatusRequest(
    @NotNull OrderStatus status
) {}
