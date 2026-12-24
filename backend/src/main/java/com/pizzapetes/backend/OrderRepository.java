package com.pizzapetes.backend;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface OrderRepository extends JpaRepository<PizzaOrder, Long> {
    List<PizzaOrder> findByUserIdOrderByCreatedAtDesc(Long userId);
    Optional<PizzaOrder> findByIdAndUserId(Long id, Long userId);
}