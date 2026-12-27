package ml.foodi.api.order.controller;

import ml.foodi.api.order.dto.*;
import ml.foodi.api.order.service.OrderService;

import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.security.Principal;
import java.util.List;

@RestController
@RequestMapping("/api/v1/restaurant/orders")
public class RestaurantOrderController {

    private final OrderService orderService;

    public RestaurantOrderController(OrderService orderService) {
        this.orderService = orderService;
    }

    @GetMapping
    public ResponseEntity<List<OrderResponse>> getOrders(
        Principal principal
    ) {
        return ResponseEntity.ok(
            orderService.getRestaurantOrders(principal.getName())
        );
    }

    @PatchMapping("/{id}/status")
    public ResponseEntity<OrderResponse> updateStatus(
        Principal principal,
        @PathVariable Long id,
        @Valid @RequestBody OrderStatusRequest request
    ) {
        return ResponseEntity.ok(
            orderService.updateStatus(
                principal.getName(), id, request.status()
            )
        );
    }
}
