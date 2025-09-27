class Certificate {
  final String id;
  final String studentName;
  final String studentEmail;
  final String certificateId;
  final CertificateType certificateType;
  final DateTime issueDate;
  final String uploadedBy;
  final String qrId;
  final String fileName;
  final String contentType;
  final int fileSize;
  final bool isActive;
  final DateTime createdAt;

  // Type-specific fields
  final String? courseName;
  final String? degreeName;
  final String? university;
  final String? paperTitle;
  final String? journalName;
  final String? doi;
  final String? companyName;
  final String? internshipRole;
  final String? duration;
  final String? patentTitle;
  final String? patentNumber;
  final String? issuingAuthority;

  Certificate({
    required this.id,
    required this.studentName,
    required this.studentEmail,
    required this.certificateId,
    required this.certificateType,
    required this.issueDate,
    required this.uploadedBy,
    required this.qrId,
    required this.fileName,
    required this.contentType,
    required this.fileSize,
    this.isActive = true,
    required this.createdAt,
    this.courseName,
    this.degreeName,
    this.university,
    this.paperTitle,
    this.journalName,
    this.doi,
    this.companyName,
    this.internshipRole,
    this.duration,
    this.patentTitle,
    this.patentNumber,
    this.issuingAuthority,
  });

  factory Certificate.fromJson(Map<String, dynamic> json) {
    return Certificate(
      id: json['id'] ?? '',
      studentName: json['studentName'] ?? '',
      studentEmail: json['studentEmail'] ?? '',
      certificateId: json['certificateId'] ?? '',
      certificateType: CertificateType.values.firstWhere(
            (e) => e.toString().split('.').last.toLowerCase() ==
            json['certificateType'].toString().toLowerCase(),
        orElse: () => CertificateType.courseCompletion,
      ),
      issueDate: json['issueDate'] != null && json['issueDate'].isNotEmpty
          ? DateTime.tryParse(json['issueDate']) ?? DateTime.now()
          : DateTime.now(),
      uploadedBy: json['uploadedBy'] ?? '',
      qrId: json['qrId'] ?? '',
      fileName: json['fileName'] ?? '',
      contentType: json['contentType'] ?? 'application/pdf',
      fileSize: json['fileSize'] ?? 0,
      isActive: json['isActive'] ?? true,
      createdAt: json['createdAt'] != null && json['createdAt'].isNotEmpty
          ? DateTime.tryParse(json['createdAt']) ?? DateTime.now()
          : DateTime.now(),
      courseName: json['courseName'],
      degreeName: json['degreeName'],
      university: json['university'],
      paperTitle: json['paperTitle'],
      journalName: json['journalName'],
      doi: json['doi'],
      companyName: json['companyName'],
      internshipRole: json['internshipRole'],
      duration: json['duration'],
      patentTitle: json['patentTitle'],
      patentNumber: json['patentNumber'],
      issuingAuthority: json['issuingAuthority'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentName': studentName,
      'studentEmail': studentEmail,
      'certificateId': certificateId,
      'certificateType': certificateType.toString().split('.').last.toUpperCase(),
      'issueDate': issueDate.toIso8601String(),
      'uploadedBy': uploadedBy,
      'qrId': qrId,
      'fileName': fileName,
      'contentType': contentType,
      'fileSize': fileSize,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      if (courseName != null) 'courseName': courseName,
      if (degreeName != null) 'degreeName': degreeName,
      if (university != null) 'university': university,
      if (paperTitle != null) 'paperTitle': paperTitle,
      if (journalName != null) 'journalName': journalName,
      if (doi != null) 'doi': doi,
      if (companyName != null) 'companyName': companyName,
      if (internshipRole != null) 'internshipRole': internshipRole,
      if (duration != null) 'duration': duration,
      if (patentTitle != null) 'patentTitle': patentTitle,
      if (patentNumber != null) 'patentNumber': patentNumber,
      if (issuingAuthority != null) 'issuingAuthority': issuingAuthority,
    };
  }

  String getDisplayName() {
    switch (certificateType) {
      case CertificateType.courseCompletion:
        return courseName ?? 'Course Certificate';
      case CertificateType.degree:
        return degreeName ?? 'Degree Certificate';
      case CertificateType.paperPublication:
        return paperTitle ?? 'Paper Publication';
      case CertificateType.internship:
        return '$companyName - $internshipRole';
      case CertificateType.patent:
        return patentTitle ?? 'Patent Certificate';
      default:
        return 'Certificate';
    }
  }

  String getTypeDisplayName() {
    switch (certificateType) {
      case CertificateType.courseCompletion:
        return 'Course Completion';
      case CertificateType.degree:
        return 'Degree';
      case CertificateType.paperPublication:
        return 'Paper Publication';
      case CertificateType.internship:
        return 'Internship';
      case CertificateType.patent:
        return 'Patent';
      default:
        return 'Certificate';
    }
  }
}

enum CertificateType {
  courseCompletion,
  degree,
  paperPublication,
  internship,
  patent
}

class CertificateVerificationResult {
  final bool isValid;
  final String message;
  final Certificate? certificate;

  CertificateVerificationResult({
    required this.isValid,
    required this.message,
    this.certificate,
  });

  factory CertificateVerificationResult.fromJson(Map<String, dynamic> json) {
    return CertificateVerificationResult(
      isValid: json['valid'] ?? false,
      message: json['message'] ?? '',
      certificate: json['certificate'] != null
          ? Certificate.fromJson(json['certificate'])
          : null,
    );
  }
}