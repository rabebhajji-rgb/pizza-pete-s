package com.pizzapetes.backend;

import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import java.util.*;

@RestController
@RequestMapping("/api/auth/me")
public class UserController {
    private final UserRepository users;

    public UserController(UserRepository users) {
        this.users = users;
    }

    @GetMapping
    public Map<String, Object> me(@AuthenticationPrincipal Long userId) {
        return json(users.findById(userId).orElseThrow());
    }

    @PutMapping
    public ResponseEntity<?> update(@AuthenticationPrincipal Long userId, @RequestBody User b) {
        User u = users.findById(userId).orElseThrow();
        if (b.email != null && !b.email.equals(u.email) && users.findByEmail(b.email).isPresent())
            return ResponseEntity.badRequest().body(Map.of("message", "Cet email est déjà utilisé"));
        if (b.firstName != null) u.firstName = b.firstName;
        if (b.lastName != null) u.lastName = b.lastName;
        if (b.email != null) u.email = b.email;
        if (b.phone != null) u.phone = b.phone;
        if (b.address != null) u.address = b.address;
        if (b.city != null) u.city = b.city;
        if (b.state != null) u.state = b.state;
        return ResponseEntity.ok(json(users.save(u)));
    }

    private Map<String, Object> json(User u) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("_id", String.valueOf(u.id));
        m.put("id", String.valueOf(u.id));
        m.put("firstName", u.firstName);
        m.put("lastName", u.lastName);
        m.put("email", u.email);
        m.put("phone", u.phone);
        m.put("address", u.address);
        m.put("city", u.city);
        m.put("state", u.state);
        return m;
    }
}