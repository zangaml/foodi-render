package ml.foodi.api.common;

import ml.foodi.api.order.dto.OrderResponse;
import ml.foodi.api.order.entity.FoodOrder;
import ml.foodi.api.order.repository.OrderRepository;
import ml.foodi.api.user.entity.User;
import ml.foodi.api.user.repository.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.security.Principal;
import java.util.List;
import java.util.Map;

/**
 * Routes utilisées par l'application mobile pour le suivi, les moyens de paiement
 * et les notifications. Les passerelles de paiement ne sont pas configurées côté serveur :
 * seuls les moyens disponibles sont annoncés au client.
 */
@RestController
@RequestMapping("/api/v1")
public class MobileSupportController {

    private final OrderRepository orderRepository;
    private final UserRepository userRepository;

    public MobileSupportController(OrderRepository orderRepository, UserRepository userRepository) {
        this.orderRepository = orderRepository;
        this.userRepository = userRepository;
    }

    private User getUser(String email) {
        return userRepository.findByEmailIgnoreCase(email)
            .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Utilisateur introuvable"));
    }

    private FoodOrder myOrder(String email, Long id) {
        return orderRepository.findByIdAndUser(id, getUser(email))
            .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Commande introuvable"));
    }

    @GetMapping("/orders/{id}/tracking")
    public Map<String, Object> tracking(Principal principal, @PathVariable Long id) {
        FoodOrder order = myOrder(principal.getName(), id);
        return Map.of("status", order.getStatus().name());
    }

    @GetMapping("/payments/methods")
    public List<Map<String, Object>> paymentMethods() {
        return List.of(
            Map.of("method", "CASH_ON_DELIVERY", "label", "Espèces à la livraison", "available", true, "sandbox", false),
            Map.of("method", "ORANGE_MONEY", "label", "Orange Money", "available", false, "sandbox", true),
            Map.of("method", "MOOV_MONEY", "label", "Moov Money", "available", false, "sandbox", true)
        );
    }

    @GetMapping("/orders/{orderId}/payments")
    public List<Map<String, Object>> payments(Principal principal, @PathVariable Long orderId) {
        myOrder(principal.getName(), orderId);
        return List.of();
    }

    @PostMapping("/orders/{orderId}/payments")
    public ResponseEntity<Map<String, Object>> pay(Principal principal, @PathVariable Long orderId,
                                                   @RequestBody Map<String, String> body) {
        myOrder(principal.getName(), orderId);
        throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
            "Paiement mobile non configuré sur ce serveur. Choisissez Espèces à la livraison.");
    }

    @PostMapping("/payments/{reference}/verify")
    public ResponseEntity<Map<String, Object>> verify(@PathVariable String reference) {
        throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Paiement introuvable : " + reference);
    }

    @GetMapping("/notifications")
    public List<Map<String, Object>> notifications() {
        return List.of();
    }

    @GetMapping("/notifications/unread-count")
    public Map<String, Integer> unreadCount() {
        return Map.of("count", 0);
    }

    @PatchMapping("/notifications/read-all")
    public Map<String, Object> markAllRead() {
        return Map.of();
    }
}