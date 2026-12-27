package ml.foodi.api.menu.controller;

import jakarta.validation.Valid;
import ml.foodi.api.menu.dto.CategoryRequest;
import ml.foodi.api.menu.dto.CategoryResponse;
import ml.foodi.api.menu.service.CategoryService;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1")
public class CategoryController {

    private final CategoryService service;

    public CategoryController(CategoryService service) {
        this.service = service;
    }

    @GetMapping("/restaurants/{restaurantId}/categories")
    public List<CategoryResponse> getByRestaurant(
        @PathVariable Long restaurantId
    ) {
        return service.getByRestaurant(restaurantId);
    }

    @PostMapping("/restaurants/{restaurantId}/categories")
    @ResponseStatus(HttpStatus.CREATED)
    public CategoryResponse create(
        @PathVariable Long restaurantId,
        @Valid @RequestBody CategoryRequest request,
        Authentication auth
    ) {
        return service.create(restaurantId, request, auth.getName());
    }

    @PutMapping("/categories/{id}")
    public CategoryResponse update(
        @PathVariable Long id,
        @Valid @RequestBody CategoryRequest request,
        Authentication auth
    ) {
        return service.update(id, request, auth.getName());
    }

    @DeleteMapping("/categories/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(
        @PathVariable Long id,
        Authentication auth
    ) {
        service.deactivate(id, auth.getName());
    }
}
