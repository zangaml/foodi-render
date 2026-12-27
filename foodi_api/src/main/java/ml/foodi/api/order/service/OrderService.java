package ml.foodi.api.order.service;

import ml.foodi.api.cart.entity.Cart;
import ml.foodi.api.cart.entity.CartItem;
import ml.foodi.api.cart.repository.CartRepository;
import ml.foodi.api.order.dto.*;
import ml.foodi.api.order.entity.*;
import ml.foodi.api.order.repository.OrderRepository;
import ml.foodi.api.restaurant.entity.Restaurant;
import ml.foodi.api.user.entity.User;
import ml.foodi.api.user.repository.UserRepository;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDateTime;
import java.util.List;

@Service
@Transactional
public class OrderService {

    private static final long DELIVERY_FEE = 1000L;

    private final OrderRepository orderRepository;
    private final CartRepository cartRepository;
    private final UserRepository userRepository;

    public OrderService(
        OrderRepository orderRepository,
        CartRepository cartRepository,
        UserRepository userRepository
    ) {
        this.orderRepository = orderRepository;
        this.cartRepository = cartRepository;
        this.userRepository = userRepository;
    }

    private User getUser(String email) {
        return userRepository.findByEmailIgnoreCase(email)
            .orElseThrow(() -> new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Utilisateur introuvable"
            ));
    }

    public OrderResponse checkout(String email, CheckoutRequest request) {
        User user = getUser(email);

        Cart cart = cartRepository.findByUser(user)
            .orElseThrow(() -> new ResponseStatusException(
                HttpStatus.BAD_REQUEST, "Votre panier est vide"
            ));

        if (cart.getItems().isEmpty()) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST, "Votre panier est vide"
            );
        }

        boolean pickup = "PICKUP".equalsIgnoreCase(request.deliveryMode());
        if (!pickup && (request.deliveryAddress() == null || request.deliveryAddress().isBlank())) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST, "Adresse de livraison obligatoire"
            );
        }

        Restaurant restaurant = cart.getItems().get(0)
            .getMenuItem().getCategory().getRestaurant();

        long subtotal = 0L;

        for (CartItem cartItem : cart.getItems()) {
            if (!cartItem.getMenuItem().isAvailable()) {
                throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Un plat de votre panier n'est plus disponible : "
                        + cartItem.getMenuItem().getName()
                );
            }

            subtotal += cartItem.getMenuItem().getPrice().longValue()
                * cartItem.getQuantity();
        }

        long deliveryFee = pickup ? 0L : DELIVERY_FEE;
        long total = subtotal + deliveryFee;

        if (request.expectedTotal() != null && request.expectedTotal() != total) {
            throw new ResponseStatusException(
                HttpStatus.CONFLICT,
                "Le prix a changé. Nouveau total : " + total + " XOF"
            );
        }

        FoodOrder order = new FoodOrder();
        order.setUser(user);
        order.setRestaurant(restaurant);
        order.setSubtotal(subtotal);
        order.setDeliveryFee(deliveryFee);
        order.setTotalAmount(total);
        order.setStatus(OrderStatus.PENDING);
        order.setDeliveryAddress(pickup ? "RETRAIT SUR PLACE" : request.deliveryAddress());
        order.setDeliveryPhone(request.deliveryPhone());
        order.setNotes(request.notes());

        for (CartItem cartItem : cart.getItems()) {
            OrderItem orderItem = new OrderItem();

            long price = cartItem.getMenuItem().getPrice().longValue();
            int quantity = cartItem.getQuantity();

            orderItem.setMenuItemId(cartItem.getMenuItem().getId());
            orderItem.setItemName(cartItem.getMenuItem().getName());
            orderItem.setUnitPrice(price);
            orderItem.setQuantity(quantity);
            orderItem.setSubtotal(price * quantity);

            order.addItem(orderItem);
        }

        FoodOrder savedOrder = orderRepository.save(order);

        cart.clearItems();
        cartRepository.save(cart);

        return toResponse(savedOrder, request);
    }

    @Transactional(readOnly = true)
    public List<OrderResponse> getMyOrders(String email) {
        User user = getUser(email);

        return orderRepository.findByUserOrderByCreatedAtDesc(user)
            .stream().map(o -> toResponse(o, null)).toList();
    }

    @Transactional(readOnly = true)
    public OrderResponse getMyOrder(String email, Long orderId) {
        User user = getUser(email);

        FoodOrder order = orderRepository.findByIdAndUser(orderId, user)
            .orElseThrow(() -> new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Commande introuvable"
            ));

        return toResponse(order, null);
    }

    public OrderResponse cancelOrder(String email, Long orderId) {
        User user = getUser(email);

        FoodOrder order = orderRepository.findByIdAndUser(orderId, user)
            .orElseThrow(() -> new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Commande introuvable"
            ));

        if (order.getStatus() != OrderStatus.PENDING) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST,
                "Seules les commandes en attente peuvent être annulées"
            );
        }

        order.setStatus(OrderStatus.CANCELLED);
        order.setUpdatedAt(LocalDateTime.now());

        return toResponse(orderRepository.save(order), null);
    }

    @Transactional(readOnly = true)
    public List<OrderResponse> getRestaurantOrders(String email) {
        User user = getUser(email);

        return orderRepository.findAll().stream()
            .filter(order -> order.getRestaurant().getOwner().getId()
                .equals(user.getId()))
            .sorted((a, b) -> b.getCreatedAt().compareTo(a.getCreatedAt()))
            .map(o -> toResponse(o, null))
            .toList();
    }

    public OrderResponse updateStatus(
        String email,
        Long orderId,
        OrderStatus newStatus
    ) {
        User user = getUser(email);

        FoodOrder order = orderRepository.findById(orderId)
            .orElseThrow(() -> new ResponseStatusException(
                HttpStatus.NOT_FOUND, "Commande introuvable"
            ));

        if (!order.getRestaurant().getOwner().getId().equals(user.getId())) {
            throw new ResponseStatusException(
                HttpStatus.FORBIDDEN,
                "Vous ne pouvez pas gérer cette commande"
            );
        }

        if (order.getStatus() == OrderStatus.CANCELLED
            || order.getStatus() == OrderStatus.DELIVERED) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST,
                "Cette commande est déjà terminée"
            );
        }

        if (newStatus == OrderStatus.PENDING
            || newStatus == OrderStatus.CANCELLED) {
            throw new ResponseStatusException(
                HttpStatus.BAD_REQUEST,
                "Statut non autorisé par cette opération"
            );
        }

        order.setStatus(newStatus);
        order.setUpdatedAt(LocalDateTime.now());

        return toResponse(orderRepository.save(order), null);
    }

    private OrderResponse toResponse(FoodOrder order, CheckoutRequest request) {
        List<OrderItemResponse> items = order.getItems().stream()
            .map(item -> new OrderItemResponse(
                item.getId(),
                item.getMenuItemId(),
                item.getItemName(),
                item.getUnitPrice(),
                item.getQuantity(),
                item.getSubtotal()
            )).toList();

        String deliveryMode = (request != null && "PICKUP".equalsIgnoreCase(request.deliveryMode())) ? "PICKUP"
            : ("RETRAIT SUR PLACE".equals(order.getDeliveryAddress()) ? "PICKUP" : "DELIVERY");
        String paymentMethod = (request != null && request.paymentMethod() != null) ? request.paymentMethod() : "CASH_ON_DELIVERY";
        String paymentStatus = "CASH_ON_DELIVERY".equals(paymentMethod) ? "UNPAID" : "UNPAID";

        return new OrderResponse(
            order.getId(),
            order.getRestaurant().getId(),
            order.getRestaurant().getName(),
            items,
            order.getSubtotal(),
            order.getDeliveryFee(),
            order.getTotalAmount(),
            "XOF",
            order.getStatus(),
            order.getDeliveryAddress(),
            order.getDeliveryPhone(),
            order.getNotes(),
            order.getCreatedAt(),
            deliveryMode,
            paymentMethod,
            paymentStatus
        );
    }
}
