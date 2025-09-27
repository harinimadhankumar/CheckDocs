package com.checkdocs;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.data.mongodb.config.EnableMongoAuditing;

@SpringBootApplication
@EnableMongoAuditing
@EnableConfigurationProperties
public class CheckDocsApplication {
    public static void main(String[] args) {
        SpringApplication.run(CheckDocsApplication.class, args);
        System.out.println("Check Docs Application Started Successfully!");
        System.out.println("Backend running on: http://localhost:8080/api");
    }
}