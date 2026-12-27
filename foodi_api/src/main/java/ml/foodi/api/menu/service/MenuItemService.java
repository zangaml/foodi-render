package ml.foodi.api.menu.service;

import ml.foodi.api.menu.dto.MenuItemRequest;
import ml.foodi.api.menu.dto.MenuItemResponse;
import ml.foodi.api.menu.entity.Category;
import ml.foodi.api.menu.entity.MenuItem;
import ml.foodi.api.menu.repository.CategoryRepository;
import ml.foodi.api.menu.repository.MenuItemRepository;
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
public class MenuItemService {

    private final MenuItemRepository itemRepository;
    private final CategoryRepository categoryRepository;
    private final RestaurantRepository restaurantRepository;
    private final UserRepository userRepository;

    public MenuItemService(
        MenuItemRepository itemRepository,
        CategoryRepository categoryRepository,
        RestaurantRepository restaurantRepository,
        UserRepository userRepository
    ) {
        this.itemRepository = itemRepository;
        this.categoryRepository = categoryRepository;
        this.restaurantRepository = restaurantRepository;
        this.userRepository = userRepository;
    }

    public MenuItemResponse create(MenuItemRequest request, String email) {
        Category category = getCategory(request.categoryId());
        verifyOwner(category.getRestaurant().getId(), email);

        MenuItem item = new MenuItem();
        applyRequest(item, request, category);

        return MenuItemResponse.from(itemRepository.save(item));
    }

    @Transactional(readOnly = true)
    public List<MenuItemResponse> getByRestaurant(Long restaurantId) {
        return itemRepository.findByCategoryRestaurantIdAndAvailableTrue(
            restaurantId
        ).stream().map(MenuItemResponse::from).toList();
    }

    @Transactional(readOnly = true)
    public List<MenuItemResponse> getByCategory(Long categoryId) {
        return itemRepository.findByCategoryIdAndAvailableTrue(categoryId)
            .stream().map(MenuItemResponse::from).toList();
    }

    @Transactional(readOnly = true)
    public List<MenuItemResponse> search(Long restaurantId, String name) {
        return itemRepository
            .findByCategoryRestaurantIdAndNameContainingIgnoreCaseAndAvailableTrue(
                restaurantId, name
            ).stream().map(MenuItemResponse::from).toList();
    }

    @Transactional(readOnly = true)
    public List<MenuItemResponse> searchGlobal(String q) {
        if (q == null || q.isBlank()) return List.of();
        String term = q.trim().toLowerCase();
        return itemRepository.findAll().stream()
            .filter(MenuItem::isAvailable)
            .filter(i -> i.getName() != null && i.getName().toLowerCase().contains(term))
            .limit(40)
            .map(MenuItemResponse::from)
            .toList();
    }

    public MenuItemResponse update(
        Long id,
        MenuItemRequest request,
        String email
    ) {
        MenuItem item = getItem(id);
        verifyOwner(item.getCategory().getRestaurant().getId(), email);

        Category category = getCategory(request.categoryId());
        verifyOwner(category.getRestaurant().getId(), email);

        applyRequest(item, request, category);

        return MenuItemResponse.from(itemRepository.save(item));
    }

    public void deactivate(Long id, String email) {
        MenuItem item = getItem(id);
        verifyOwner(item.getCategory().getRestaurant().getId(), email);
        item.setAvailable(false);
        itemRepository.save(item);
    }

    public MenuItemResponse setAvailability(
        Long id, boolean available, String email
    ) {
        MenuItem item = getItem(id);
        verifyOwner(item.getCategory().getRestaurant().getId(), email);
        item.setAvailable(available);
        return MenuItemResponse.from(itemRepository.save(item));
    }

    private void applyRequest(
        MenuItem item,
        MenuItemRequest request,
        Category category
    ) {
        item.setName(request.name().trim());
        item.setDescription(request.description());
        item.setPrice(request.price());
        item.setImageUrl(request.imageUrl());
        item.setCategory(category);
    }

    private MenuItem getItem(Long id) {
        return itemRepository.findById(id)
            .orElseThrow(() -> new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Plat introuvable"
            ));
    }

    private Category getCategory(Long id) {
        return categoryRepository.findById(id)
            .filter(Category::isActive)
            .orElseThrow(() -> new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Catégorie introuvable"
            ));
    }

    private void verifyOwner(Long restaurantId, String email) {
        User user = userRepository.findByEmailIgnoreCase(email)
            .orElseThrow(() -> new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Utilisateur introuvable"
            ));

        if (user.getRole() != UserRole.RESTAURATEUR) {
            throw new ResponseStatusException(
                HttpStatus.FORBIDDEN, "Accès réservé aux restaurateurs"
            );
        }

        var restaurant = restaurantRepository.findById(restaurantId)
            .orElseThrow(() -> new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Restaurant introuvable"
            ));

        if (!restaurant.getOwner().getId().equals(user.getId())) {
            throw new ResponseStatusException(
                HttpStatus.FORBIDDEN, "Restaurant non autorisé"
            );
        }
    }
}
