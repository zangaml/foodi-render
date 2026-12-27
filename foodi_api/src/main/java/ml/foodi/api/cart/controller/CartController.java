package ml.foodi.api.cart.controller;

import ml.foodi.api.cart.dto.*;
import ml.foodi.api.cart.service.CartService;

import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;

@RestController
@RequestMapping("/api/v1/cart")
public class CartController {

    private final CartService cartService;

    public CartController(CartService cartService) {
        this.cartService = cartService;
    }

    @GetMapping
    public ResponseEntity<CartResponse> getCart(Principal principal) {
        return ResponseEntity.ok(cartService.getCart(principal.getName()));
    }

    @PostMapping("/items")
    public ResponseEntity<CartResponse> addItem(
        Principal principal,
        @Valid @RequestBody AddCartItemRequest request
    ) {
        return ResponseEntity.ok(
            cartService.addItem(principal.getName(), request)
        );
    }

    @PatchMapping("/items/{itemId}")
    public ResponseEntity<CartResponse> updateItem(
        Principal principal,
        @PathVariable Long itemId,
        @Valid @RequestBody UpdateCartItemRequest request
    ) {
        return ResponseEntity.ok(
            cartService.updateItem(principal.getName(), itemId, request)
        );
    }

    @DeleteMapping("/items/{itemId}")
    public ResponseEntity<CartResponse> removeItem(
        Principal principal,
        @PathVariable Long itemId
    ) {
        return ResponseEntity.ok(
            cartService.removeItem(principal.getName(), itemId)
        );
    }

    @DeleteMapping
    public ResponseEntity<Void> clearCart(Principal principal) {
        cartService.clearCart(principal.getName());
        return ResponseEntity.noContent().build();
    }
}
