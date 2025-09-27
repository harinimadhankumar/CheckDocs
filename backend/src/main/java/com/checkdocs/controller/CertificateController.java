package com.checkdocs.controller;

import com.checkdocs.model.Certificate;
import com.checkdocs.service.AuthService;
import com.checkdocs.service.CertificateService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@RestController
@RequestMapping("/certificates")
@CrossOrigin(origins = "*")
public class CertificateController {
    
    @Autowired
    private CertificateService certificateService;
    
    @Autowired
    private AuthService authService;
    
    @PostMapping("/upload")
    public ResponseEntity<?> uploadCertificate(
            @RequestParam("studentName") String studentName,
            @RequestParam("studentEmail") String studentEmail,
            @RequestParam("certificateId") String certificateId,
            @RequestParam("certificateType") String certificateTypeStr,
            @RequestParam("issueDate") String issueDateStr,
            @RequestParam("file") MultipartFile file,
            @RequestParam Map<String, String> allParams,
            @RequestHeader("Authorization") String authorization) {
        
        try {
            System.out.println("Upload request received:");
            System.out.println("Student Name: " + studentName);
            System.out.println("Student Email: " + studentEmail);
            System.out.println("Certificate ID: " + certificateId);
            System.out.println("Certificate Type: " + certificateTypeStr);
            System.out.println("Issue Date: " + issueDateStr);
            System.out.println("File: " + file.getOriginalFilename());
            System.out.println("All params: " + allParams);
            
            String token = authorization.replace("Bearer ", "");
            var user = authService.getUserFromToken(token);
            
            // Parse certificate type
            Certificate.CertificateType certificateType;
            try {
                certificateType = Certificate.CertificateType.valueOf(certificateTypeStr.toUpperCase());
            } catch (IllegalArgumentException e) {
                throw new RuntimeException("Invalid certificate type: " + certificateTypeStr);
            }
            
            // Parse issue date
            LocalDateTime issueDate;
            try {
                issueDate = LocalDateTime.parse(issueDateStr, DateTimeFormatter.ISO_LOCAL_DATE_TIME);
            } catch (Exception e) {
                issueDate = java.time.LocalDate.parse(issueDateStr).atStartOfDay();
            }
            
            // Extract type-specific fields
            Map<String, String> typeSpecificFields = new HashMap<>();
            switch (certificateType) {
                case COURSECOMPLETION:
                    typeSpecificFields.put("courseName", allParams.get("courseName"));
                    break;
                case DEGREE:
                    typeSpecificFields.put("degreeName", allParams.get("degreeName"));
                    typeSpecificFields.put("university", allParams.get("university"));
                    break;
                case PAPERPUBLICATION:
                    typeSpecificFields.put("paperTitle", allParams.get("paperTitle"));
                    typeSpecificFields.put("journalName", allParams.get("journalName"));
                    typeSpecificFields.put("doi", allParams.get("doi"));
                    break;
                case INTERNSHIP:
                    typeSpecificFields.put("companyName", allParams.get("companyName"));
                    typeSpecificFields.put("internshipRole", allParams.get("internshipRole"));
                    typeSpecificFields.put("duration", allParams.get("duration"));
                    break;
                case PATENT:
                    typeSpecificFields.put("patentTitle", allParams.get("patentTitle"));
                    typeSpecificFields.put("patentNumber", allParams.get("patentNumber"));
                    typeSpecificFields.put("issuingAuthority", allParams.get("issuingAuthority"));
                    break;
            }
            
            Certificate certificate = certificateService.uploadCertificate(
                studentName, studentEmail, certificateId, certificateType, issueDate, file, user, typeSpecificFields);
            
            Map<String, Object> response = new HashMap<>();
            response.put("success", true);
            response.put("message", "Certificate uploaded successfully");
            response.put("certificateId", certificate.getId());
            response.put("qrId", certificate.getQrId());
            response.put("fileSize", certificate.getFileSize());
            
            System.out.println("Upload successful: " + certificate.getId());
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            System.err.println("Upload error: " + e.getMessage());
            e.printStackTrace();
            
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", e.getMessage());
            
            return ResponseEntity.badRequest().body(response);
        }
    }
    
    @GetMapping("/student")
    public ResponseEntity<?> getStudentCertificates(
            @RequestHeader("Authorization") String authorization) {
        
        try {
            String token = authorization.replace("Bearer ", "");
            var user = authService.getUserFromToken(token);
            
            List<Certificate> certificates = certificateService.getStudentCertificates(user.getEmail());
            
            Map<String, Object> response = new HashMap<>();
            response.put("success", true);
            response.put("certificates", certificates.stream().map(this::mapCertificateToResponse).toList());
            
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", e.getMessage());
            
            return ResponseEntity.badRequest().body(response);
        }
    }
    
    @GetMapping("/download/{id}")
    public ResponseEntity<?> downloadCertificate(
            @PathVariable String id,
            @RequestHeader("Authorization") String authorization) {
        
        try {
            System.out.println("Download request for certificate ID: " + id);
            String token = authorization.replace("Bearer ", "");
            authService.getUserFromToken(token);
            
            Certificate certificate = certificateService.getCertificateById(id);
            System.out.println("Certificate found: " + certificate.getFileName());
            System.out.println("File size: " + certificate.getFileSize() + " bytes");
            System.out.println("QR ID: " + certificate.getQrId());
            
            byte[] fileData = certificate.getFileData();
            if (fileData == null || fileData.length == 0) {
                throw new RuntimeException("Certificate file data is missing or empty");
            }
            
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_PDF);
            headers.setContentDispositionFormData("attachment", certificate.getFileName());
            headers.setContentLength(fileData.length);
            
            System.out.println("Serving QR-embedded PDF, size: " + fileData.length);
            
            return new ResponseEntity<>(fileData, headers, HttpStatus.OK);
        } catch (Exception e) {
            System.err.println("Download error: " + e.getMessage());
            e.printStackTrace();
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", e.getMessage());
            
            return ResponseEntity.badRequest().body(response);
        }
    }
    
    @GetMapping("/verify")
    public ResponseEntity<?> verifyCertificate(@RequestParam("certificateId") String certificateId) {
        try {
            Optional<Certificate> certificate = certificateService.verifyCertificateByCertificateId(certificateId);
            
            Map<String, Object> response = new HashMap<>();
            if (certificate.isPresent()) {
                Certificate cert = certificate.get();
                response.put("success", true);
                response.put("valid", true);
                response.put("message", "Certificate is valid");
                response.put("certificate", mapCertificateToResponse(cert));
            } else {
                response.put("success", true);
                response.put("valid", false);
                response.put("message", "Certificate is not valid or not found");
            }
            
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", e.getMessage());
            
            return ResponseEntity.badRequest().body(response);
        }
    }
    
    @GetMapping("/search")
    public ResponseEntity<?> searchCertificate(
            @RequestParam("certificateId") String certificateId,
            @RequestParam(value = "certificateType", required = false) String certificateTypeStr) {
        
        try {
            Optional<Certificate> certificate = certificateService.searchCertificateByCertificateId(certificateId);
            
            Map<String, Object> response = new HashMap<>();
            if (certificate.isPresent()) {
                Certificate cert = certificate.get();
                response.put("success", true);
                response.put("found", true);
                response.put("certificate", mapCertificateToResponse(cert));
            } else {
                response.put("success", true);
                response.put("found", false);
                response.put("message", "Certificate not found");
            }
            
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", e.getMessage());
            
            return ResponseEntity.badRequest().body(response);
        }
    }
    
    @GetMapping("/all")
    public ResponseEntity<?> getAllCertificates(@RequestHeader("Authorization") String authorization) {
        try {
            System.out.println("Getting all certificates...");
            String token = authorization.replace("Bearer ", "");
            authService.getUserFromToken(token);
            
            List<Certificate> certificates = certificateService.getAllActiveCertificates();
            System.out.println("Found " + certificates.size() + " certificates");
            
            Map<String, Object> response = new HashMap<>();
            response.put("success", true);
            response.put("certificates", certificates.stream().map(this::mapCertificateToResponse).toList());
            
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            System.err.println("Error getting all certificates: " + e.getMessage());
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", e.getMessage());
            
            return ResponseEntity.badRequest().body(response);
        }
    }
    
    @GetMapping("/view/{id}")
    public ResponseEntity<?> viewCertificateForVerification(
            @PathVariable String id,
            @RequestHeader("Authorization") String authorization) {
        
        try {
            String token = authorization.replace("Bearer ", "");
            authService.getUserFromToken(token);
            
            Certificate certificate = certificateService.getCertificateById(id);
            
            byte[] fileData = certificate.getFileData();
            if (fileData == null || fileData.length == 0) {
                throw new RuntimeException("Certificate file data is missing");
            }
            
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_PDF);
            headers.setContentLength(fileData.length);
            
            return new ResponseEntity<>(fileData, headers, HttpStatus.OK);
        } catch (Exception e) {
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", e.getMessage());
            
            return ResponseEntity.badRequest().body(response);
        }
    }
    
    private Map<String, Object> mapCertificateToResponse(Certificate cert) {
        Map<String, Object> certMap = new HashMap<>();
        certMap.put("id", cert.getId());
        certMap.put("studentName", cert.getStudentName() != null ? cert.getStudentName() : "");
        certMap.put("studentEmail", cert.getStudentEmail() != null ? cert.getStudentEmail() : "");
        certMap.put("certificateId", cert.getCertificateId() != null ? cert.getCertificateId() : "");
        certMap.put("certificateType", cert.getCertificateType() != null ? cert.getCertificateType().toString() : "");
        certMap.put("issueDate", cert.getIssueDate() != null ? cert.getIssueDate().toString() : "");
        certMap.put("uploadedBy", cert.getUploadedBy() != null ? cert.getUploadedBy() : "");
        certMap.put("qrId", cert.getQrId() != null ? cert.getQrId() : "");
        certMap.put("fileName", cert.getFileName() != null ? cert.getFileName() : "");
        certMap.put("contentType", cert.getContentType() != null ? cert.getContentType() : "application/pdf");
        certMap.put("fileSize", cert.getFileSize());
        certMap.put("isActive", cert.isActive());
        certMap.put("createdAt", cert.getCreatedAt() != null ? cert.getCreatedAt().toString() : "");
        
        // Add type-specific fields
        switch (cert.getCertificateType()) {
            case COURSECOMPLETION:
                certMap.put("courseName", cert.getCourseName());
                break;
            case DEGREE:
                certMap.put("degreeName", cert.getDegreeName());
                certMap.put("university", cert.getUniversity());
                break;
            case PAPERPUBLICATION:
                certMap.put("paperTitle", cert.getPaperTitle());
                certMap.put("journalName", cert.getJournalName());
                certMap.put("doi", cert.getDoi());
                break;
            case INTERNSHIP:
                certMap.put("companyName", cert.getCompanyName());
                certMap.put("internshipRole", cert.getInternshipRole());
                certMap.put("duration", cert.getDuration());
                break;
            case PATENT:
                certMap.put("patentTitle", cert.getPatentTitle());
                certMap.put("patentNumber", cert.getPatentNumber());
                certMap.put("issuingAuthority", cert.getIssuingAuthority());
                break;
        }
        
        return certMap;
    }
}