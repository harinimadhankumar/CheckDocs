package com.checkdocs.controller;

import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

@RestController
@CrossOrigin(origins = "*")
public class RootController {
    
    @GetMapping("/")
    public Map<String, Object> root() {
        Map<String, Object> response = new HashMap<>();
        response.put("success", true);
        response.put("message", "Welcome to CheckDocs API");
        response.put("version", "1.0.0");
        response.put("endpoints", Map.of(
            "auth", "/auth/*",
            "certificates", "/certificates/*",
            "test", "/test/*"
        ));
        return response;
    }
}