package com.checkdocs.model;

import org.springframework.data.annotation.Id;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.mongodb.core.mapping.Document;
import org.springframework.data.mongodb.core.index.Indexed;

import java.time.LocalDateTime;

@Document(collection = "certificates")
public class Certificate {
    @Id
    private String id;
    
    private String studentName;
    
    private String studentEmail;
    
    @Indexed
    private String certificateId;
    
    private CertificateType certificateType;
    
    // Common fields
    private LocalDateTime issueDate;
    private String uploadedBy;
    private String qrId;
    private byte[] fileData;
    private String fileName;
    private String contentType;
    private long fileSize;
    private boolean isActive = true;
    
    @CreatedDate
    private LocalDateTime createdAt;
    
    // Course Completion Certificate fields
    private String courseName;
    
    // Degree Certificate fields
    private String degreeName;
    private String university;
    
    // Paper Publication Certificate fields
    private String paperTitle;
    private String journalName;
    private String doi;
    
    // Internship Certificate fields
    private String companyName;
    private String internshipRole;
    private String duration;
    
    // Patent Certificate fields
    private String patentTitle;
    private String patentNumber;
    private String issuingAuthority;
    
    // Constructors
    public Certificate() {}
    
    public Certificate(String studentName, String studentEmail, String certificateId, 
                      CertificateType certificateType, LocalDateTime issueDate, String uploadedBy) {
        this.studentName = studentName;
        this.studentEmail = studentEmail;
        this.certificateId = certificateId;
        this.certificateType = certificateType;
        this.issueDate = issueDate;
        this.uploadedBy = uploadedBy;
    }
    
    // Getters and Setters
    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    
    public String getStudentName() { return studentName; }
    public void setStudentName(String studentName) { this.studentName = studentName; }
    
    public String getStudentEmail() { return studentEmail; }
    public void setStudentEmail(String studentEmail) { this.studentEmail = studentEmail; }
    
    public String getCertificateId() { return certificateId; }
    public void setCertificateId(String certificateId) { this.certificateId = certificateId; }
    
    public CertificateType getCertificateType() { return certificateType; }
    public void setCertificateType(CertificateType certificateType) { this.certificateType = certificateType; }
    
    public LocalDateTime getIssueDate() { return issueDate; }
    public void setIssueDate(LocalDateTime issueDate) { this.issueDate = issueDate; }
    
    public String getUploadedBy() { return uploadedBy; }
    public void setUploadedBy(String uploadedBy) { this.uploadedBy = uploadedBy; }
    
    public String getQrId() { return qrId; }
    public void setQrId(String qrId) { this.qrId = qrId; }
    
    public byte[] getFileData() { return fileData; }
    public void setFileData(byte[] fileData) { this.fileData = fileData; }
    
    public String getFileName() { return fileName; }
    public void setFileName(String fileName) { this.fileName = fileName; }
    
    public String getContentType() { return contentType; }
    public void setContentType(String contentType) { this.contentType = contentType; }
    
    public long getFileSize() { return fileSize; }
    public void setFileSize(long fileSize) { this.fileSize = fileSize; }
    
    public boolean isActive() { return isActive; }
    public void setActive(boolean active) { isActive = active; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    
    // Course Completion fields
    public String getCourseName() { return courseName; }
    public void setCourseName(String courseName) { this.courseName = courseName; }
    
    // Degree fields
    public String getDegreeName() { return degreeName; }
    public void setDegreeName(String degreeName) { this.degreeName = degreeName; }
    
    public String getUniversity() { return university; }
    public void setUniversity(String university) { this.university = university; }
    
    // Paper Publication fields
    public String getPaperTitle() { return paperTitle; }
    public void setPaperTitle(String paperTitle) { this.paperTitle = paperTitle; }
    
    public String getJournalName() { return journalName; }
    public void setJournalName(String journalName) { this.journalName = journalName; }
    
    public String getDoi() { return doi; }
    public void setDoi(String doi) { this.doi = doi; }
    
    // Internship fields
    public String getCompanyName() { return companyName; }
    public void setCompanyName(String companyName) { this.companyName = companyName; }
    
    public String getInternshipRole() { return internshipRole; }
    public void setInternshipRole(String internshipRole) { this.internshipRole = internshipRole; }
    
    public String getDuration() { return duration; }
    public void setDuration(String duration) { this.duration = duration; }
    
    // Patent fields
    public String getPatentTitle() { return patentTitle; }
    public void setPatentTitle(String patentTitle) { this.patentTitle = patentTitle; }
    
    public String getPatentNumber() { return patentNumber; }
    public void setPatentNumber(String patentNumber) { this.patentNumber = patentNumber; }
    
    public String getIssuingAuthority() { return issuingAuthority; }
    public void setIssuingAuthority(String issuingAuthority) { this.issuingAuthority = issuingAuthority; }
    
    public enum CertificateType {
        COURSECOMPLETION,
        DEGREE,
        PAPERPUBLICATION,
        INTERNSHIP,
        PATENT
    }
} 