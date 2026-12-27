package ml.foodi.api.restaurant.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record RestaurantRequest(

    @NotBlank
    @Size(max = 120)
    String name,

    @NotBlank
    @Size(max = 1000)
    String description,

    @NotBlank
    String category,

    @NotBlank
    String city,

    @NotBlank
    String address,

    String phone,
    String imageUrl,
    Double latitude,
    Double longitude
) {}
