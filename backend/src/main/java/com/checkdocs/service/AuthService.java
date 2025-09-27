package com.checkdocs.service;

import com.checkdocs.config.JwtTokenProvider;
import com.checkdocs.model.User;
import com.checkdocs.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;

import java.util.Optional;

@Service
public class AuthService {
    
    @Autowired
    private UserRepository userRepository;
    
    @Autowired
    private JwtTokenProvider jwtTokenProvider;
    
    private final BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder();
    
    // Secret keys
    private static final String ADMIN_SECRET_KEY = "TOPSECRET123";
    private static final String EMPLOYER_SECRET_KEY = "EMPLOYERKEY123";
    
    public String registerUser(String name, String email, String password, String role, String secretKey) {
        // Check if user already exists
        if (userRepository.existsByEmail(email)) {
            throw new RuntimeException("User already exists with this email");
        }
        
        // Validate secret keys
        if ("ADMIN".equalsIgnoreCase(role) && !ADMIN_SECRET_KEY.equals(secretKey)) {
            throw new RuntimeException("Invalid secret key for admin registration");
        }
        
        if ("EMPLOYER".equalsIgnoreCase(role) && !EMPLOYER_SECRET_KEY.equals(secretKey)) {
            throw new RuntimeException("Invalid secret key for employer registration");
        }
        
        User user = new User();
        user.setName(name);
        user.setEmail(email);
        user.setPassword(passwordEncoder.encode(password));
        
        try {
            user.setRole(User.UserRole.valueOf(role.toUpperCase()));
        } catch (IllegalArgumentException e) {
            throw new RuntimeException("Invalid role specified");
        }
        
        if ("ADMIN".equalsIgnoreCase(role) || "EMPLOYER".equalsIgnoreCase(role)) {
            user.setSecretKey(secretKey);
        }
        
        userRepository.save(user);
        
        return "User registered successfully. Please login to continue.";
    }
    
    public String loginUser(String email, String password) {
        Optional<User> userOpt = userRepository.findByEmail(email);
        if (userOpt.isEmpty()) {
            throw new RuntimeException("User not found with this email");
        }
        
        User user = userOpt.get();
        
        // Verify password
        if (!passwordEncoder.matches(password, user.getPassword())) {
            throw new RuntimeException("Invalid password");
        }
        
        // Generate JWT token
        String token = jwtTokenProvider.generateToken(user.getEmail(), user.getRole().toString(), user.getId());
        System.out.println("Generated JWT token for user: " + email + ", role: " + user.getRole());
        return token;
    }
    
    public User getUserFromToken(String token) {
        String email = jwtTokenProvider.getEmailFromToken(token);
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new RuntimeException("User not found"));
    }
}