package com.pizzapetes.backend;

import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import java.time.Instant;
import java.util.*;

@RestController
@RequestMapping("/api/orders")
public class OrderController {
    private final OrderRepository orders;

    public OrderController(OrderRepository orders) {
        this.orders = orders;
    }

    @PostMapping
    @Transactional
    public ResponseEntity<?> create(@AuthenticationPrincipal Long userId, @RequestBody PizzaOrder body) {
        if (body.isFavorite) clearFavorites(userId);
        body.id = null;
        body.userId = userId;
        body.createdAt = Instant.now();
        body.status = "En préparation";
        if (body.pizzaType == null || body.pizzaType.isBlank()) body.pizzaType = "Neptune (Thon)";
        return ResponseEntity.status(201).body(json(orders.save(body)));
    }

    @GetMapping({"", "/my"})
    public List<Map<String, Object>> mine(@AuthenticationPrincipal Long userId) {
        return orders.findByUserIdOrderByCreatedAtDesc(userId).stream().map(this::json).toList();
    }

    @PutMapping("/{id}/favorite")
    @Transactional
    public ResponseEntity<?> favorite(@AuthenticationPrincipal Long userId, @PathVariable Long id) {
        PizzaOrder order = orders.findByIdAndUserId(id, userId).orElse(null);
        if (order == null) return ResponseEntity.status(404).body(Map.of("message", "Commande introuvable"));
        boolean newState = !order.isFavorite;
        if (newState) clearFavorites(userId);
        order.isFavorite = newState;
        return ResponseEntity.ok(json(orders.save(order)));
    }

    private void clearFavorites(Long userId) {
        orders.findByUserIdOrderByCreatedAtDesc(userId).forEach(o -> o.isFavorite = false);
    }

    private Map<String, Object> json(PizzaOrder o) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("_id", String.valueOf(o.id));
        m.put("id", String.valueOf(o.id));
        m.put("user", String.valueOf(o.userId));
        m.put("pizzaType", o.pizzaType);
        m.put("method", o.method);
        m.put("size", o.size);
        m.put("crust", o.crust);
        m.put("qty", o.qty);
        m.put("toppings", o.toppings);
        m.put("totalPrice", o.totalPrice);
        m.put("isFavorite", o.isFavorite);
        m.put("status", o.status);
        m.put("createdAt", o.createdAt);
        return m;
    }
}