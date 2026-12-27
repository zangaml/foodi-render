package ml.foodi.api.restaurant.controller;

import jakarta.validation.Valid;
import ml.foodi.api.restaurant.dto.RestaurantRequest;
import ml.foodi.api.restaurant.dto.RestaurantResponse;
import ml.foodi.api.restaurant.service.RestaurantService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/restaurants")
public class RestaurantController {

    private final RestaurantService restaurantService;

    public RestaurantController(RestaurantService restaurantService) {
        this.restaurantService = restaurantService;
    }

    @GetMapping
    public List<RestaurantResponse> getAll(
        @RequestParam(required = false) String q,
        @RequestParam(required = false) String category
    ) {
        if ((q != null && !q.isBlank()) || (category != null && !category.isBlank())) {
            return restaurantService.search(q, null, category);
        }
        return restaurantService.getAll();
    }

    @GetMapping("/types")
    public List<String> getTypes() {
        return restaurantService.getTypes();
    }

    @GetMapping("/search")
    public List<RestaurantResponse> search(
        @RequestParam(required = false) String name,
        @RequestParam(required = false) String q,
        @RequestParam(required = false) String city,
        @RequestParam(required = false) String category
    ) {
        String term = (q != null && !q.isBlank()) ? q : name;
        return restaurantService.search(term, city, category);
    }

    @GetMapping("/{id}")
    public RestaurantResponse getById(@PathVariable Long id) {
        return restaurantService.getById(id);
    }

    @PostMapping
    public ResponseEntity<RestaurantResponse> create(
        @Valid @RequestBody RestaurantRequest request,
        Authentication authentication
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
            .body(restaurantService.create(
                request,
                authentication.getName()
            ));
    }

    @PutMapping("/{id}")
    public RestaurantResponse update(
        @PathVariable Long id,
        @Valid @RequestBody RestaurantRequest request,
        Authentication authentication
    ) {
        return restaurantService.update(
            id,
            request,
            authentication.getName()
        );
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deactivate(
        @PathVariable Long id,
        Authentication authentication
    ) {
        restaurantService.deactivate(id, authentication.getName());
        return ResponseEntity.noContent().build();
    }
}
