package com.pizzapetes.backend;

import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class AuthController {
    private final UserRepository users;
    private final BCryptPasswordEncoder encoder;
    private final JwtService jwt;

    public AuthController(UserRepository users, BCryptPasswordEncoder encoder, JwtService jwt) {
        this.users = users;
        this.encoder = encoder;
        this.jwt = jwt;
    }

    @PostMapping("/register")
    public ResponseEntity<?> register(@RequestBody User body) {
        String p = body.password == null ? "" : body.password;
        boolean strong = p.length() >= 8
                && p.matches(".*[A-Z].*") && p.matches(".*[a-z].*")
                && p.matches(".*[0-9].*") && p.matches(".*[^A-Za-z0-9\\s].*");
        if (!strong) return error("Le mot de passe doit contenir au moins 8 caractères, une majuscule, une minuscule, un chiffre ET un caractère spécial.");

        if (blank(body.firstName) || blank(body.lastName) || blank(body.email)
                || blank(body.address) || blank(body.city) || blank(body.state))
            return error("Veuillez remplir tous les champs obligatoires");

        if (users.findByEmail(body.email).isPresent()) return error("Cet email est déjà utilisé");

        body.id = null;
        body.password = encoder.encode(p);
        if (body.phone == null) body.phone = "";
        User saved = users.save(body);
        return ResponseEntity.status(201).body(response(saved));
    }

    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody User body) {
        User user = users.findByEmail(body.email).orElse(null);
        if (user == null || body.password == null || !encoder.matches(body.password, user.password))
            return error("Email ou mot de passe incorrect");
        return ResponseEntity.ok(response(user));
    }

    private Map<String, Object> response(User u) {
        return Map.of("token", jwt.createToken(u.id), "user", Map.of(
                "id", String.valueOf(u.id), "firstName", u.firstName, "lastName", u.lastName,
                "email", u.email, "phone", u.phone, "address", u.address,
                "city", u.city, "state", u.state));
    }

    private boolean blank(String s) {
        return s == null || s.isBlank();
    }

    private ResponseEntity<?> error(String message) {
        return ResponseEntity.badRequest().body(Map.of("message", message));
    }
}