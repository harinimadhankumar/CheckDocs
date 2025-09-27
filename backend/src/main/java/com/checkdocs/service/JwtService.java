package com.checkdocs.service;

import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.stereotype.Service;

@Service
public class JwtService {
    public String extractUsername(String token) {
        // implement token parsing logic
        return null;
    }

    public boolean isTokenValid(String token, UserDetails userDetails) {
        // implement token validation logic
        return true;
    }
}
