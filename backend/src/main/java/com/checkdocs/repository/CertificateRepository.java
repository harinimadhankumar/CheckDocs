package com.checkdocs.repository;

import com.checkdocs.model.Certificate;
import org.springframework.data.mongodb.repository.MongoRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface CertificateRepository extends MongoRepository<Certificate, String> {
    List<Certificate> findByStudentEmail(String studentEmail);
    Optional<Certificate> findByCertificateId(String certificateId);
    Optional<Certificate> findByQrId(String qrId);
    List<Certificate> findByUploadedBy(String uploadedBy);
    List<Certificate> findByIsActiveTrue();
    List<Certificate> findByCertificateType(Certificate.CertificateType certificateType);
    List<Certificate> findByCertificateTypeAndCertificateId(Certificate.CertificateType certificateType, String certificateId);
} 