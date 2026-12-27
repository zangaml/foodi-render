package ml.foodi.api.order.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record CheckoutRequest(
    @Size(max = 500) String deliveryAddress,
    @NotBlank @Size(max = 30) String deliveryPhone,
    @Size(max = 1000) String notes,
    String deliveryMode,
    String paymentMethod,
    Long expectedTotal
) {}
