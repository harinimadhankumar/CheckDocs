package com.checkdocs.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDateTime;

public class CertificateRequest {
    @NotBlank(message = "Student name is required")
    private String studentName;
    
    @NotBlank(message = "Registration number is required")
    private String regNo;
    
    @NotBlank(message = "Course is required")
    private String course;
    
    @NotNull(message = "Issue date is required")
    private LocalDateTime issueDate;
    
    @NotNull(message = "File is required")
    private MultipartFile file;
    
    // Constructors
    public CertificateRequest() {}
    
    // Getters and Setters
    public String getStudentName() { return studentName; }
    public void setStudentName(String studentName) { this.studentName = studentName; }
    
    public String getRegNo() { return regNo; }
    public void setRegNo(String regNo) { this.regNo = regNo; }
    
    public String getCourse() { return course; }
    public void setCourse(String course) { this.course = course; }
    
    public LocalDateTime getIssueDate() { return issueDate; }
    public void setIssueDate(LocalDateTime issueDate) { this.issueDate = issueDate; }
    
    public MultipartFile getFile() { return file; }
    public void setFile(MultipartFile file) { this.file = file; }
}