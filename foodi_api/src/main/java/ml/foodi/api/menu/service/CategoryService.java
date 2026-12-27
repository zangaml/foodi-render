package ml.foodi.api.menu.service;

import ml.foodi.api.menu.dto.CategoryRequest;
import ml.foodi.api.menu.dto.CategoryResponse;
import ml.foodi.api.menu.entity.Category;
import ml.foodi.api.menu.repository.CategoryRepository;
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
public class CategoryService {

    private final CategoryRepository categoryRepository;
    private final RestaurantRepository restaurantRepository;
    private final UserRepository userRepository;

    public CategoryService(
        CategoryRepository categoryRepository,
        RestaurantRepository restaurantRepository,
        UserRepository userRepository
    ) {
        this.categoryRepository = categoryRepository;
        this.restaurantRepository = restaurantRepository;
        this.userRepository = userRepository;
    }

    public CategoryResponse create(
        Long restaurantId,
        CategoryRequest request,
        String email
    ) {
        Restaurant restaurant = getOwnedRestaurant(restaurantId, email);

        if (categoryRepository.existsByRestaurantIdAndNameIgnoreCase(
            restaurantId, request.name().trim()
        )) {
            throw new ResponseStatusException(
                HttpStatus.CONFLICT,
                "Cette catégorie existe déjà"
            );
        }

        Category category = new Category();
        category.setName(request.name().trim());
        category.setDescription(request.description());
        category.setImageUrl(request.imageUrl());
        category.setRestaurant(restaurant);

        return CategoryResponse.from(categoryRepository.save(category));
    }

    @Transactional(readOnly = true)
    public List<CategoryResponse> getByRestaurant(Long restaurantId) {
        return categoryRepository.findByRestaurantIdAndActiveTrue(restaurantId)
            .stream().map(CategoryResponse::from).toList();
    }

    public CategoryResponse update(
        Long id,
        CategoryRequest request,
        String email
    ) {
        Category category = getCategory(id);
        getOwnedRestaurant(category.getRestaurant().getId(), email);

        category.setName(request.name().trim());
        category.setDescription(request.description());
        category.setImageUrl(request.imageUrl());

        return CategoryResponse.from(categoryRepository.save(category));
    }

    public void deactivate(Long id, String email) {
        Category category = getCategory(id);
        getOwnedRestaurant(category.getRestaurant().getId(), email);
        category.setActive(false);
        categoryRepository.save(category);
    }

    private Category getCategory(Long id) {
        return categoryRepository.findById(id)
            .orElseThrow(() -> new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Catégorie introuvable"
            ));
    }

    private Restaurant getOwnedRestaurant(Long id, String email) {
        User user = userRepository.findByEmailIgnoreCase(email)
            .orElseThrow(() -> new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Utilisateur introuvable"
            ));

        if (user.getRole() != UserRole.RESTAURATEUR) {
            throw new ResponseStatusException(
                HttpStatus.FORBIDDEN, "Accès réservé aux restaurateurs"
            );
        }

        Restaurant restaurant = restaurantRepository.findById(id)
            .orElseThrow(() -> new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Restaurant introuvable"
            ));

        if (!restaurant.getOwner().getId().equals(user.getId())) {
            throw new ResponseStatusException(
                HttpStatus.FORBIDDEN, "Restaurant non autorisé"
            );
        }

        return restaurant;
    }
}
