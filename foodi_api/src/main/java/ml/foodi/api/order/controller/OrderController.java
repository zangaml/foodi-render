package ml.foodi.api.order.controller;

import ml.foodi.api.order.dto.*;
import ml.foodi.api.order.service.OrderService;

import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.util.List;

@RestController
@RequestMapping("/api/v1/orders")
public class OrderController {

    private final OrderService orderService;

    public OrderController(OrderService orderService) {
        this.orderService = orderService;
    }

    @PostMapping("/checkout")
    public ResponseEntity<OrderResponse> checkout(
        Principal principal,
        @Valid @RequestBody CheckoutRequest request
    ) {
        return ResponseEntity.ok(
            orderService.checkout(principal.getName(), request)
        );
    }

    @GetMapping
    public ResponseEntity<List<OrderResponse>> getMyOrders(
        Principal principal
    ) {
        return ResponseEntity.ok(
            orderService.getMyOrders(principal.getName())
        );
    }

    @GetMapping("/{id}")
    public ResponseEntity<OrderResponse> getMyOrder(
        Principal principal,
        @PathVariable Long id
    ) {
        return ResponseEntity.ok(
            orderService.getMyOrder(principal.getName(), id)
        );
    }

    @PatchMapping("/{id}/cancel")
    public ResponseEntity<OrderResponse> cancelOrder(
        Principal principal,
        @PathVariable Long id
    ) {
        return ResponseEntity.ok(
            orderService.cancelOrder(principal.getName(), id)
        );
    }
}
