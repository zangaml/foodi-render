package ml.foodi.api.cart.service;

import ml.foodi.api.cart.dto.*;
import ml.foodi.api.cart.entity.Cart;
import ml.foodi.api.cart.entity.CartItem;
import ml.foodi.api.cart.repository.CartRepository;
import ml.foodi.api.cart.repository.CartItemRepository;
import ml.foodi.api.menu.entity.MenuItem;
import ml.foodi.api.menu.repository.MenuItemRepository;
import ml.foodi.api.user.entity.User;
import ml.foodi.api.user.repository.UserRepository;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

@Service
@Transactional
public class CartService {

    private final CartRepository cartRepository;
    private final CartItemRepository cartItemRepository;
    private final MenuItemRepository menuItemRepository;
    private final UserRepository userRepository;

    public CartService(
        CartRepository cartRepository,
        CartItemRepository cartItemRepository,
        MenuItemRepository menuItemRepository,
        UserRepository userRepository
    ) {
        this.cartRepository = cartRepository;
        this.cartItemRepository = cartItemRepository;
        this.menuItemRepository = menuItemRepository;
        this.userRepository = userRepository;
    }

    private User getUser(String email) {
        return userRepository.findByEmailIgnoreCase(email)
            .orElseThrow(() -> new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Utilisateur introuvable"
            ));
    }

    private Cart getOrCreateCart(User user) {
        return cartRepository.findByUser(user).orElseGet(() -> {
            Cart cart = new Cart();
            cart.setUser(user);
            return cartRepository.save(cart);
        });
    }

    public CartResponse getCart(String email) {
        User user = getUser(email);
        return toResponse(getOrCreateCart(user));
    }

    public CartResponse addItem(String email, AddCartItemRequest request) {
        User user = getUser(email);
        Cart cart = getOrCreateCart(user);

        MenuItem menuItem = menuItemRepository.findById(request.menuItemId())
            .orElseThrow(() -> new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Plat introuvable"
            ));

        if (!menuItem.isAvailable()) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST, "Ce plat n'est pas disponible"
            );
        }

        if (!cart.getItems().isEmpty()) {
            Long currentRestaurantId = cart.getItems().get(0)
                .getMenuItem().getCategory().getRestaurant().getId();

            Long newRestaurantId = menuItem.getCategory()
                .getRestaurant().getId();

            if (!currentRestaurantId.equals(newRestaurantId)) {
                throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    "Votre panier contient déjà des plats d'un autre restaurant. Videz-le avant de continuer."
                );
            }
        }

        CartItem existing = cart.getItems().stream()
            .filter(item -> item.getMenuItem().getId().equals(menuItem.getId()))
            .findFirst()
            .orElse(null);

        if (existing != null) {
            existing.setQuantity(existing.getQuantity() + request.quantity());
        } else {
            CartItem item = new CartItem();
            item.setMenuItem(menuItem);
            item.setQuantity(request.quantity());
            cart.addItem(item);
        }

        return toResponse(cartRepository.save(cart));
    }

    public CartResponse updateItem(
        String email,
        Long itemId,
        UpdateCartItemRequest request
    ) {
        Cart cart = getOrCreateCart(getUser(email));

        CartItem item = cartItemRepository.findByIdAndCartId(
            itemId, cart.getId()
        ).orElseThrow(() -> new ResponseStatusException(
            HttpStatus.NOT_FOUND, "Article introuvable dans votre panier"
        ));

        item.setQuantity(request.quantity());
        return toResponse(cartRepository.save(cart));
    }

    public CartResponse removeItem(String email, Long itemId) {
        Cart cart = getOrCreateCart(getUser(email));

        CartItem item = cartItemRepository.findByIdAndCartId(
            itemId, cart.getId()
        ).orElseThrow(() -> new ResponseStatusException(
            HttpStatus.NOT_FOUND, "Article introuvable"
        ));

        cart.removeItem(item);
        return toResponse(cartRepository.save(cart));
    }

    public void clearCart(String email) {
        Cart cart = getOrCreateCart(getUser(email));
        cart.clearItems();
        cartRepository.save(cart);
    }

    private CartResponse toResponse(Cart cart) {
        List<CartItemResponse> items = cart.getItems().stream()
            .map(item -> {
                long price = item.getMenuItem().getPrice().longValue();
                long subtotal = price * item.getQuantity();

                return new CartItemResponse(
                    item.getId(),
                    item.getMenuItem().getId(),
                    item.getMenuItem().getName(),
                    item.getMenuItem().getImageUrl(),
                    price,
                    item.getQuantity(),
                    subtotal
                );
            }).toList();

        long total = items.stream()
            .mapToLong(CartItemResponse::subtotal)
            .sum();
        int itemCount = items.stream().mapToInt(CartItemResponse::quantity).sum();
        String restaurantName = cart.getItems().isEmpty() ? null
            : cart.getItems().get(0).getMenuItem().getCategory().getRestaurant().getName();

        return new CartResponse(cart.getId(), items, total, itemCount, "XOF", restaurantName);
    }
}
