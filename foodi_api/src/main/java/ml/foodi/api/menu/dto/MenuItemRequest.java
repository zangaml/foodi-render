package ml.foodi.api.menu.dto;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record MenuItemRequest(
    @NotBlank @Size(max = 150) String name,
    @NotBlank @Size(max = 1000) String description,
    @NotNull @Min(1) Integer price,
    String imageUrl,
    @NotNull Long categoryId
) {}
