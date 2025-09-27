package com.checkdocs.service;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Service;

@Service
public class EmailService {
    
    @Autowired
    private JavaMailSender mailSender;
    
    public void sendOTP(String to, String name, String otp) {
        try {
            SimpleMailMessage message = new SimpleMailMessage();
            message.setTo(to);
            message.setSubject("CheckDocs - Your OTP for Login");
            message.setText(buildOTPMessage(name, otp));
            message.setFrom("noreply@checkdocs.com");
            
            mailSender.send(message);
        } catch (Exception e) {
            throw new RuntimeException("Failed to send OTP email: " + e.getMessage());
        }
    }
    
    public void sendWelcomeMessage(String to, String name, String role) {
        try {
            SimpleMailMessage message = new SimpleMailMessage();
            message.setTo(to);
            message.setSubject("Welcome to CheckDocs");
            message.setText(buildWelcomeMessage(name, role));
            message.setFrom("noreply@checkdocs.com");
            
            mailSender.send(message);
        } catch (Exception e) {
            System.err.println("Failed to send welcome email: " + e.getMessage());
        }
    }
    
    public void sendCertificateUploadConfirmation(String to, String adminName, String studentName, String course) {
        try {
            SimpleMailMessage message = new SimpleMailMessage();
            message.setTo(to);
            message.setSubject("Certificate Upload Confirmation - CheckDocs");
            message.setText(buildCertificateConfirmationMessage(adminName, studentName, course));
            message.setFrom("noreply@checkdocs.com");
            
            mailSender.send(message);
        } catch (Exception e) {
            System.err.println("Failed to send certificate confirmation email: " + e.getMessage());
        }
    }
    
    private String buildOTPMessage(String name, String otp) {
        return String.format(
            "Dear %s,\n\n" +
            "Your OTP for CheckDocs login is: %s\n\n" +
            "This OTP is valid for 10 minutes.\n\n" +
            "If you didn't request this OTP, please ignore this email.\n\n" +
            "Best regards,\n" +
            "CheckDocs Team",
            name, otp
        );
    }
    
    private String buildWelcomeMessage(String name, String role) {
        return String.format(
            "Dear %s,\n\n" +
            "Welcome to CheckDocs - Digital Certificate Verification System!\n\n" +
            "Your account has been successfully created with the role: %s\n\n" +
            "You can now login using OTP verification.\n\n" +
            "Features available to you:\n" +
            "%s\n\n" +
            "Thank you for choosing CheckDocs!\n\n" +
            "Best regards,\n" +
            "CheckDocs Team",
            name, role, getRoleFeatures(role)
        );
    }
    
    private String buildCertificateConfirmationMessage(String adminName, String studentName, String course) {
        return String.format(
            "Dear %s,\n\n" +
            "Certificate upload confirmation:\n\n" +
            "Student Name: %s\n" +
            "Course: %s\n" +
            "Upload Time: %s\n\n" +
            "The certificate has been successfully processed and QR code has been embedded.\n\n" +
            "Best regards,\n" +
            "CheckDocs Team",
            adminName, studentName, course, java.time.LocalDateTime.now().toString()
        );
    }
    
    private String getRoleFeatures(String role) {
        switch (role.toUpperCase()) {
            case "ADMIN":
                return "- Upload student certificates\n- Generate QR codes\n- Manage certificate database";
            case "STUDENT":
                return "- View your certificates\n- Download QR-embedded PDFs\n- Secure access to personal documents";
            case "EMPLOYER":
                return "- Verify certificates via QR scan\n- Manual certificate search\n- Instant verification results";
            default:
                return "- Access to CheckDocs platform";
        }
    }
}