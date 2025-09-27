package com.checkdocs.service;

import com.checkdocs.model.Certificate;
import com.checkdocs.model.User;
import com.checkdocs.repository.CertificateRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@Service
public class CertificateService {
    
    @Autowired
    private CertificateRepository certificateRepository;
    
    @Autowired
    private QRCodeService qrCodeService;
    
    @Autowired
    private PDFService pdfService;
    
    @Autowired
    private EmailService emailService;
    
    public Certificate uploadCertificate(String studentName, String studentEmail, String certificateId, 
                                       Certificate.CertificateType certificateType, LocalDateTime issueDate, 
                                       MultipartFile file, User uploadedByUser, Map<String, String> typeSpecificFields) throws Exception {
        
        System.out.println("CertificateService.uploadCertificate called");
        System.out.println("Student: " + studentName + ", Email: " + studentEmail + ", Certificate ID: " + certificateId);
        System.out.println("Certificate Type: " + certificateType);
        
        // Validate file
        if (file.isEmpty()) {
            throw new RuntimeException("File is required");
        }
        
        String contentType = file.getContentType();
        System.out.println("File content type: " + contentType);
        System.out.println("File size: " + file.getSize() + " bytes");
        
        if (contentType == null || !contentType.equals("application/pdf")) {
            throw new RuntimeException("Only PDF files are allowed. Received: " + contentType);
        }
        
        // Check for duplicate certificate
        Optional<Certificate> existingCert = certificateRepository.findByCertificateId(certificateId);
        if (existingCert.isPresent()) {
            throw new RuntimeException("Certificate already exists with this certificate ID");
        }
        
        // Generate QR ID
        String qrId = qrCodeService.generateQRId();
        System.out.println("Generated QR ID: " + qrId);
        
        // Process PDF with QR code
        byte[] originalPdfData = file.getBytes();
        System.out.println("Original PDF size: " + originalPdfData.length);
        
        // Validate PDF format
        if (!pdfService.isPDF(originalPdfData)) {
            throw new RuntimeException("Invalid PDF file format");
        }
        
        // Embed QR code into PDF
        System.out.println("Embedding QR code into PDF...");
        byte[] processedPdfData = pdfService.embedQRCodeInPDF(originalPdfData, qrId);
        System.out.println("QR embedding completed. New PDF size: " + processedPdfData.length);
        
        if (processedPdfData.length == 0) {
            throw new RuntimeException("Failed to process PDF - resulting file is empty");
        }
        
        // Create certificate record
        System.out.println("Creating certificate record in database...");
        Certificate certificate = new Certificate();
        certificate.setStudentName(studentName);
        certificate.setStudentEmail(studentEmail);
        certificate.setCertificateId(certificateId);
        certificate.setCertificateType(certificateType);
        certificate.setIssueDate(issueDate);
        certificate.setUploadedBy(uploadedByUser.getEmail());
        certificate.setQrId(qrId);
        certificate.setFileData(processedPdfData); // Store QR-embedded PDF
        certificate.setFileName(file.getOriginalFilename());
        certificate.setContentType(file.getContentType());
        certificate.setFileSize(processedPdfData.length);
        
        // Set type-specific fields
        setTypeSpecificFields(certificate, certificateType, typeSpecificFields);
        
        Certificate savedCertificate = certificateRepository.save(certificate);
        System.out.println("Certificate saved with ID: " + savedCertificate.getId());
        System.out.println("QR ID stored: " + savedCertificate.getQrId());
        
        // Send confirmation email
        try {
            emailService.sendCertificateUploadConfirmation(
                uploadedByUser.getEmail(),
                uploadedByUser.getName(),
                studentName,
                getDisplayName(certificateType, typeSpecificFields)
            );
            System.out.println("Confirmation email sent");
        } catch (Exception e) {
            System.err.println("Failed to send confirmation email: " + e.getMessage());
            // Don't fail the upload if email fails
        }
        
        return savedCertificate;
    }
    
    private void setTypeSpecificFields(Certificate certificate, Certificate.CertificateType type, Map<String, String> fields) {
        switch (type) {
            case COURSECOMPLETION:
                certificate.setCourseName(fields.get("courseName"));
                break;
            case DEGREE:
                certificate.setDegreeName(fields.get("degreeName"));
                certificate.setUniversity(fields.get("university"));
                break;
            case PAPERPUBLICATION:
                certificate.setPaperTitle(fields.get("paperTitle"));
                certificate.setJournalName(fields.get("journalName"));
                certificate.setDoi(fields.get("doi"));
                break;
            case INTERNSHIP:
                certificate.setCompanyName(fields.get("companyName"));
                certificate.setInternshipRole(fields.get("internshipRole"));
                certificate.setDuration(fields.get("duration"));
                break;
            case PATENT:
                certificate.setPatentTitle(fields.get("patentTitle"));
                certificate.setPatentNumber(fields.get("patentNumber"));
                certificate.setIssuingAuthority(fields.get("issuingAuthority"));
                break;
        }
    }
    
    private String getDisplayName(Certificate.CertificateType type, Map<String, String> fields) {
        switch (type) {
            case COURSECOMPLETION:
                return fields.get("courseName");
            case DEGREE:
                return fields.get("degreeName");
            case PAPERPUBLICATION:
                return fields.get("paperTitle");
            case INTERNSHIP:
                return fields.get("companyName") + " - " + fields.get("internshipRole");
            case PATENT:
                return fields.get("patentTitle");
            default:
                return "Certificate";
        }
    }
    
    public List<Certificate> getStudentCertificates(String studentEmail) {
        return certificateRepository.findByStudentEmail(studentEmail);
    }
    
    public Certificate getCertificateById(String id) {
        return certificateRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Certificate not found"));
    }
    
    public Optional<Certificate> verifyCertificateByQR(String qrText) {
        String qrId = qrCodeService.extractQRId(qrText);
        if (qrId == null) {
            return Optional.empty();
        }
        
        return certificateRepository.findByQrId(qrId);
    }
    
    public Optional<Certificate> searchCertificateByCertificateId(String certificateId) {
        return certificateRepository.findByCertificateId(certificateId);
    }
    
    public Optional<Certificate> verifyCertificateByCertificateId(String certificateId) {
        return certificateRepository.findByCertificateId(certificateId);
    }
    
    public List<Certificate> getAllActiveCertificates() {
        List<Certificate> certificates = certificateRepository.findAll();
        System.out.println("Total certificates in database: " + certificates.size());
        return certificates.stream()
                .filter(Certificate::isActive)
                .sorted((a, b) -> b.getCreatedAt().compareTo(a.getCreatedAt())) // Sort by newest first
                .collect(java.util.stream.Collectors.toList());
    }
    
    public List<Certificate> getCertificatesByUploader(String uploaderEmail) {
        return certificateRepository.findByUploadedBy(uploaderEmail);
    }
    
    public List<Certificate> getCertificatesByType(Certificate.CertificateType type) {
        return certificateRepository.findByCertificateType(type);
    }
}