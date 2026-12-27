package ml.foodi.api.menu.controller;

import jakarta.validation.Valid;
import ml.foodi.api.menu.dto.MenuItemRequest;
import ml.foodi.api.menu.dto.MenuItemResponse;
import ml.foodi.api.menu.service.MenuItemService;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1")
public class MenuItemController {

    private final MenuItemService service;

    public MenuItemController(MenuItemService service) {
        this.service = service;
    }

    @GetMapping("/restaurants/{restaurantId}/menu")
    public List<MenuItemResponse> getMenu(
        @PathVariable Long restaurantId
    ) {
        return service.getByRestaurant(restaurantId);
    }

    @GetMapping("/categories/{categoryId}/items")
    public List<MenuItemResponse> getByCategory(
        @PathVariable Long categoryId
    ) {
        return service.getByCategory(categoryId);
    }

    @GetMapping("/restaurants/{restaurantId}/menu/search")
    public List<MenuItemResponse> search(
        @PathVariable Long restaurantId,
        @RequestParam String name
    ) {
        return service.search(restaurantId, name);
    }

    @GetMapping("/menu-items/search")
    public List<MenuItemResponse> searchGlobal(@RequestParam("q") String q) {
        return service.searchGlobal(q);
    }

    @PostMapping("/menu-items")
    @ResponseStatus(HttpStatus.CREATED)
    public MenuItemResponse create(
        @Valid @RequestBody MenuItemRequest request,
        Authentication auth
    ) {
        return service.create(request, auth.getName());
    }

    @PutMapping("/menu-items/{id}")
    public MenuItemResponse update(
        @PathVariable Long id,
        @Valid @RequestBody MenuItemRequest request,
        Authentication auth
    ) {
        return service.update(id, request, auth.getName());
    }

    @PatchMapping("/menu-items/{id}/availability")
    public MenuItemResponse availability(
        @PathVariable Long id,
        @RequestParam boolean available,
        Authentication auth
    ) {
        return service.setAvailability(id, available, auth.getName());
    }

    @DeleteMapping("/menu-items/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(
        @PathVariable Long id,
        Authentication auth
    ) {
        service.deactivate(id, auth.getName());
    }
}
