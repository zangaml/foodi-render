package ml.foodi.api.cart.dto;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;

public record AddCartItemRequest(
    @NotNull Long menuItemId,
    @NotNull @Min(1) Integer quantity
) {}
