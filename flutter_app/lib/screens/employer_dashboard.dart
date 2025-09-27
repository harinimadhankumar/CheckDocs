import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../models/user.dart';
import '../models/certificate.dart';
import '../utils/constants.dart';
import 'login_screen.dart';

class EmployerDashboard extends StatefulWidget {
  const EmployerDashboard({super.key});

  @override
  State<EmployerDashboard> createState() => _EmployerDashboardState();
}

class _EmployerDashboardState extends State<EmployerDashboard> {
  User? _currentUser;
  final _certificateIdController = TextEditingController();

  bool _isSearching = false;
  Certificate? _searchResult;
  String _verificationMessage = '';
  bool _isVerified = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    _currentUser = await AuthService.getCurrentUser();
    setState(() {});
  }

  Future<void> _searchCertificate() async {
    if (_certificateIdController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter certificate number'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    setState(() {
      _isSearching = true;
      _searchResult = null;
      _verificationMessage = '';
      _isVerified = false;
    });

    final result = await ApiService.searchCertificate(
      _certificateIdController.text.trim(),
    );

    setState(() {
      _isSearching = false;
      if (result['success'] && result['found']) {
        _searchResult = result['certificate'];
      } else {
        _searchResult = null;
      }
    });

    if (!result['success'] || !result['found']) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Invalid Certificate Number'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _verifyCertificate() async {
    if (_searchResult == null) return;

    final result = await ApiService.verifyCertificateByCertificateId(_searchResult!.certificateId);

    setState(() {
      if (result.isValid) {
        _verificationMessage = 'Certificate Verified – Real';
        _isVerified = true;
      } else {
        _verificationMessage = 'Fake Certificate Detected';
        _isVerified = false;
      }
    });
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
            (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Certificate Verification'),
        actions: [
          PopupMenuButton(
            onSelected: (value) {
              if (value == 'logout') _logout();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.accent,
                      child: Text(
                        _currentUser?.name.substring(0, 1).toUpperCase() ?? 'E',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome, ${_currentUser?.name ?? 'Employer'}!',
                            style: AppTextStyles.heading3,
                          ),
                          Text(
                            _currentUser?.email ?? '',
                            style: AppTextStyles.body2,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'EMPLOYER',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.accent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Certificate Verification Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.verified_user,
                          color: AppColors.primary,
                          size: 28,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Certificate Verification',
                          style: AppTextStyles.heading3,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _certificateIdController,
                      decoration: const InputDecoration(
                        labelText: 'Certificate Number',
                        hintText: 'Enter certificate number to verify',
                        prefixIcon: Icon(Icons.numbers),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isSearching ? null : _searchCertificate,
                        icon: _isSearching
                            ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                            : const Icon(Icons.search),
                        label: Text(_isSearching ? 'Searching...' : 'View Certificate'),
                      ),
                    ),

                    // Certificate Details and PDF Viewer
                    if (_searchResult != null) ...[
                      const SizedBox(height: AppSpacing.lg),
                      const Divider(),
                      const SizedBox(height: AppSpacing.md),

                      // Certificate Header
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.primary),
                        ),
                        child: Text(
                          '${_searchResult!.getTypeDisplayName()} – ${_getInstitutionName(_searchResult!)} – Cert#${_searchResult!.certificateId}',
                          style: AppTextStyles.heading3.copyWith(
                            color: AppColors.primary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Certificate Metadata
                      _CertificateDetails(certificate: _searchResult!),
                      const SizedBox(height: AppSpacing.md),

                      // PDF Viewer
                      Container(
                        height: 400,
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: FutureBuilder<Map<String, dynamic>>(
                            future: ApiService.viewCertificateForVerification(_searchResult!.id),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting) {
                                return const Center(child: CircularProgressIndicator());
                              }

                              if (snapshot.hasError || !snapshot.hasData || !snapshot.data!['success']) {
                                return const Center(
                                  child: Text('Failed to load certificate PDF'),
                                );
                              }

                              return SfPdfViewer.memory(
                                snapshot.data!['data'],
                                enableDoubleTapZooming: true,
                                enableTextSelection: false,
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Verify Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _verifyCertificate,
                          icon: const Icon(Icons.verified),
                          label: const Text('Verify Certificate'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.success,
                            padding: const EdgeInsets.all(AppSpacing.md),
                          ),
                        ),
                      ),

                      // Verification Result
                      if (_verificationMessage.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: _isVerified
                                ? AppColors.success.withOpacity(0.1)
                                : AppColors.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _isVerified ? AppColors.success : AppColors.error,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _isVerified ? Icons.check_circle : Icons.error,
                                color: _isVerified ? AppColors.success : AppColors.error,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  _verificationMessage,
                                  style: AppTextStyles.body1.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: _isVerified ? AppColors.success : AppColors.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getInstitutionName(Certificate certificate) {
    switch (certificate.certificateType) {
      case CertificateType.courseCompletion:
        return certificate.courseName ?? 'Course';
      case CertificateType.degree:
        return certificate.university ?? 'University';
      case CertificateType.paperPublication:
        return certificate.journalName ?? 'Journal';
      case CertificateType.internship:
        return certificate.companyName ?? 'Company';
      case CertificateType.patent:
        return certificate.issuingAuthority ?? 'Authority';
    }
  }

  @override
  void dispose() {
    _certificateIdController.dispose();
    super.dispose();
  }
}

class _CertificateDetails extends StatelessWidget {
  final Certificate certificate;

  const _CertificateDetails({required this.certificate});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DetailRow(
            label: 'Student Name',
            value: certificate.studentName,
            icon: Icons.person,
          ),
          _DetailRow(
            label: 'Certificate Number',
            value: certificate.certificateId,
            icon: Icons.numbers,
          ),
          ..._getTypeSpecificDetails(),
          _DetailRow(
            label: 'Issue Date',
            value: certificate.issueDate.toString().split(' ')[0],
            icon: Icons.date_range,
          ),
          _DetailRow(
            label: 'Uploaded By',
            value: certificate.uploadedBy,
            icon: Icons.admin_panel_settings,
          ),
          _DetailRow(
            label: 'Status',
            value: certificate.isActive ? 'Active & Valid' : 'Inactive',
            icon: certificate.isActive ? Icons.check_circle : Icons.error,
            valueColor: certificate.isActive ? AppColors.success : AppColors.error,
          ),
        ],
      ),
    );
  }

  List<Widget> _getTypeSpecificDetails() {
    switch (certificate.certificateType) {
      case CertificateType.courseCompletion:
        return [
          _DetailRow(
            label: 'Course',
            value: certificate.courseName ?? '',
            icon: Icons.book,
          ),
        ];
      case CertificateType.degree:
        return [
          _DetailRow(
            label: 'Degree Name',
            value: certificate.degreeName ?? '',
            icon: Icons.school,
          ),
          _DetailRow(
            label: 'University',
            value: certificate.university ?? '',
            icon: Icons.account_balance,
          ),
        ];
      case CertificateType.paperPublication:
        return [
          _DetailRow(
            label: 'Paper Title',
            value: certificate.paperTitle ?? '',
            icon: Icons.article,
          ),
          _DetailRow(
            label: 'Journal',
            value: certificate.journalName ?? '',
            icon: Icons.library_books,
          ),
          _DetailRow(
            label: 'DOI',
            value: certificate.doi ?? '',
            icon: Icons.link,
          ),
        ];
      case CertificateType.internship:
        return [
          _DetailRow(
            label: 'Company',
            value: certificate.companyName ?? '',
            icon: Icons.business,
          ),
          _DetailRow(
            label: 'Role',
            value: certificate.internshipRole ?? '',
            icon: Icons.work,
          ),
          _DetailRow(
            label: 'Duration',
            value: certificate.duration ?? '',
            icon: Icons.schedule,
          ),
        ];
      case CertificateType.patent:
        return [
          _DetailRow(
            label: 'Patent Title',
            value: certificate.patentTitle ?? '',
            icon: Icons.lightbulb,
          ),
          _DetailRow(
            label: 'Patent Number',
            value: certificate.patentNumber ?? '',
            icon: Icons.confirmation_number,
          ),
          _DetailRow(
            label: 'Issuing Authority',
            value: certificate.issuingAuthority ?? '',
            icon: Icons.gavel,
          ),
        ];
    }
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;

  const _DetailRow({
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '$label: ',
            style: AppTextStyles.body2,
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.body1.copyWith(
                fontWeight: FontWeight.w500,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}