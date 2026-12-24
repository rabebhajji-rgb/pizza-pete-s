package com.pizzapetes.backend;

import jakarta.persistence.*;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "orders")
public class PizzaOrder {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    public Long id;
    public Long userId;
    public String pizzaType;
    public String method;
    public String size;
    public String crust;
    public Integer qty;
    @ElementCollection(fetch = FetchType.EAGER)
    @CollectionTable(name = "order_toppings")
    public List<String> toppings = new ArrayList<>();
    public Double totalPrice;
    public boolean isFavorite;
    public String status = "En préparation";
    public Instant createdAt;
}