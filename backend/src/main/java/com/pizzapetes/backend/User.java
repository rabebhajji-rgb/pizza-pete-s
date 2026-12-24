package com.pizzapetes.backend;

import jakarta.persistence.*;

@Entity
@Table(name = "users")
public class User {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    public Long id;
    public String firstName;
    public String lastName;
    @Column(unique = true, nullable = false)
    public String email;
    public String password;
    public String phone;
    public String address;
    public String city;
    public String state;
}