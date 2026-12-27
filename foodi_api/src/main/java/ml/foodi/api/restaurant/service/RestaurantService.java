package ml.foodi.api.restaurant.service;

import ml.foodi.api.restaurant.dto.RestaurantRequest;
import ml.foodi.api.restaurant.dto.RestaurantResponse;
import ml.foodi.api.restaurant.entity.Restaurant;
import ml.foodi.api.restaurant.repository.RestaurantRepository;
import ml.foodi.api.user.entity.User;
import ml.foodi.api.user.entity.UserRole;
import ml.foodi.api.user.repository.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

@Service
@Transactional
public class RestaurantService {

    private final RestaurantRepository restaurantRepository;
    private final UserRepository userRepository;

    public RestaurantService(
        RestaurantRepository restaurantRepository,
        UserRepository userRepository
    ) {
        this.restaurantRepository = restaurantRepository;
        this.userRepository = userRepository;
    }

    public RestaurantResponse create(
        RestaurantRequest request,
        String email
    ) {
        User owner = getUser(email);

        if (owner.getRole() != UserRole.RESTAURATEUR) {
            throw new ResponseStatusException(
                HttpStatus.FORBIDDEN,
                "Seuls les restaurateurs peuvent créer un restaurant"
            );
        }

        Restaurant restaurant = new Restaurant();
        applyRequest(restaurant, request);
        restaurant.setOwner(owner);

        return RestaurantResponse.from(
            restaurantRepository.save(restaurant)
        );
    }

    @Transactional(readOnly = true)
    public List<RestaurantResponse> getAll() {
        return restaurantRepository
            .findByActiveTrueOrderByCreatedAtDesc()
            .stream()
            .map(RestaurantResponse::from)
            .toList();
    }

    @Transactional(readOnly = true)
    public List<String> getTypes() {
        return restaurantRepository.findByActiveTrueOrderByCreatedAtDesc().stream()
            .map(Restaurant::getCategory)
            .filter(c -> c != null && !c.isBlank())
            .distinct()
            .sorted()
            .toList();
    }

    @Transactional(readOnly = true)
    public RestaurantResponse getById(Long id) {
        Restaurant restaurant = restaurantRepository.findById(id)
            .filter(Restaurant::isActive)
            .orElseThrow(() -> new ResponseStatusException(
                HttpStatus.NOT_FOUND,
                "Restaurant introuvable"
            ));

        return RestaurantResponse.from(restaurant);
    }

    public RestaurantResponse update(
        Long id,
        RestaurantRequest request,
        String email
    ) {
        Restaurant restaurant = getOwnedRestaurant(id, email);

        applyRequest(restaurant, request);

        return RestaurantResponse.from(
            restaurantRepository.save(restaurant)
        );
    }

    public void deactivate(Long id, String email) {
        Restaurant restaurant = getOwnedRestaurant(id, email);
        restaurant.setActive(false);
        restaurantRepository.save(restaurant);
    }

    @Transactional(readOnly = true)
    public List<RestaurantResponse> search(
        String name,
        String city,
        String category
    ) {
        return restaurantRepository.findByActiveTrueOrderByCreatedAtDesc()
            .stream()
            .filter(r -> name == null || name.isBlank() ||
                r.getName().toLowerCase().contains(name.toLowerCase()))
            .filter(r -> city == null || city.isBlank() ||
                (r.getCity() != null && r.getCity().equalsIgnoreCase(city)))
            .filter(r -> category == null || category.isBlank() ||
                (r.getCategory() != null && r.getCategory().equalsIgnoreCase(category)))
            .map(RestaurantResponse::from)
            .toList();
    }

    private User getUser(String email) {
        return userRepository.findByEmailIgnoreCase(email)
            .orElseThrow(() -> new ResponseStatusException(
                HttpStatus.NOT_FOUND,
                "Utilisateur introuvable"
            ));
    }

    private Restaurant getOwnedRestaurant(Long id, String email) {
        Restaurant restaurant = restaurantRepository.findById(id)
            .orElseThrow(() -> new ResponseStatusException(
                HttpStatus.NOT_FOUND,
                "Restaurant introuvable"
            ));

        if (!restaurant.getOwner().getEmail().equalsIgnoreCase(email)) {
            throw new ResponseStatusException(
                HttpStatus.FORBIDDEN,
                "Vous ne possédez pas ce restaurant"
            );
        }

        return restaurant;
    }

    private void applyRequest(
        Restaurant restaurant,
        RestaurantRequest request
    ) {
        restaurant.setName(request.name());
        restaurant.setDescription(request.description());
        restaurant.setCategory(request.category());
        restaurant.setCity(request.city());
        restaurant.setAddress(request.address());
        restaurant.setPhone(request.phone());
        restaurant.setImageUrl(request.imageUrl());
        restaurant.setLatitude(request.latitude());
        restaurant.setLongitude(request.longitude());
    }
}
