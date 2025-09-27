import 'package:flutter/material.dart';
import 'dart:typed_data';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../services/file_service.dart';
import '../models/user.dart';
import '../models/certificate.dart';
import '../utils/constants.dart';
import 'login_screen.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  User? _currentUser;
  List<Certificate> _certificates = [];
  bool _isLoading = true;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    _currentUser = await AuthService.getCurrentUser();
    if (_currentUser != null) {
      final result = await ApiService.getStudentCertificates();

      if (result['success']) {
        _certificates = result['certificates'] ?? [];
      }
    }

    setState(() => _isLoading = false);
  }

  Future<void> _searchCertificates() async {
    final searchName = _searchController.text.trim();
    if (searchName.isEmpty) {
      _loadData();
      return;
    }

    setState(() => _isLoading = true);

    final result = await ApiService.getStudentCertificates();

    try {
      if (result['success']) {
        setState(() {
          _certificates = result['certificates'] ?? [];
          _isLoading = false;
        });
      } else {
        setState(() {
          _certificates = [];
          _isLoading = false;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result['message'] ?? 'Search failed')),
          );
        }
      }
    } catch (e) {
      print('Error in search: $e');
      setState(() {
        _certificates = [];
        _isLoading = false;
      });
    }
  }

  Future<void> _downloadCertificate(Certificate certificate) async {
    print('Starting download for certificate: ${certificate.fileName}');

    // Show loading snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            ),
            SizedBox(width: 16),
            Text('Downloading certificate...'),
          ],
        ),
        duration: Duration(seconds: 2),
      ),
    );

    try {
      print('Downloading certificate from API...');
      final result = await ApiService.downloadCertificate(certificate.id);
      print('API download result: ${result['success']}');

      if (result['success']) {
        final Uint8List data = result['data'];
        print('Downloaded data size: ${data.length} bytes');

        // Save file to Downloads/DocScanner
        final filePath = await FileService.saveFileToDownloads(data, certificate.fileName);

        if (mounted) {
          if (filePath != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Certificate downloaded in folder: /storage/emulated/0/Download/DocScanner/'),
                backgroundColor: AppColors.success,
                duration: Duration(seconds: 3),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Failed to save certificate. Please try again.'),
                backgroundColor: AppColors.error,
              ),
            );
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message']),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      print('Download error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download failed: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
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
        title: const Text('My Certificates'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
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
                        backgroundColor: AppColors.secondary,
                        child: Text(
                          _currentUser?.name.substring(0, 1).toUpperCase() ?? 'S',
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
                              'Hello, ${_currentUser?.name ?? 'Student'}!',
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
                                color: AppColors.secondary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'STUDENT',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.secondary,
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

              // Search bar
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        labelText: 'Search by name',
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Enter student name',
                      ),
                      onChanged: (value) {
                        if (value.isEmpty) {
                          _loadData();
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  ElevatedButton(
                    onPressed: _searchCertificates,
                    child: const Text('Search'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Statistics
              Row(
                children: [
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.description,
                                  color: AppColors.secondary,
                                  size: 24,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  'My Certificates',
                                  style: AppTextStyles.body2,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                _certificates.length.toString(),
                                style: AppTextStyles.heading2.copyWith(
                                  color: AppColors.secondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.verified,
                                  color: AppColors.success,
                                  size: 24,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  'Verified',
                                  style: AppTextStyles.body2,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                _certificates.where((c) => c.isActive).length.toString(),
                                style: AppTextStyles.heading2.copyWith(
                                  color: AppColors.success,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Certificates list
              Text(
                'Your Certificates',
                style: AppTextStyles.heading3,
              ),
              const SizedBox(height: AppSpacing.md),

              if (_certificates.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      children: [
                        Icon(
                          Icons.description_outlined,
                          size: 64,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'No certificates found',
                          style: AppTextStyles.body1,
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          'Your certificates will appear here once uploaded by admin',
                          style: AppTextStyles.body2,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else
                ..._certificates.map((certificate) => Card(
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: _getTypeColor(certificate.certificateType).withOpacity(0.1),
                              child: Icon(
                                _getTypeIcon(certificate.certificateType),
                                color: _getTypeColor(certificate.certificateType),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    certificate.getDisplayName(),
                                    style: AppTextStyles.heading3,
                                  ),
                                  Text(
                                    'Certificate ID: ${certificate.certificateId}',
                                    style: AppTextStyles.body2,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: certificate.isActive
                                    ? AppColors.success.withOpacity(0.1)
                                    : AppColors.error.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                certificate.isActive ? 'Verified' : 'Inactive',
                                style: AppTextStyles.caption.copyWith(
                                  color: certificate.isActive
                                      ? AppColors.success
                                      : AppColors.error,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Icon(
                              Icons.person,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              certificate.studentName,
                              style: AppTextStyles.body2,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Icon(
                              Icons.date_range,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              certificate.issueDate.toString().split(' ')[0],
                              style: AppTextStyles.body2,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () async {
                                _downloadCertificate(certificate);
                              },
                              icon: const Icon(Icons.download),
                              label: const Text('Download'),
                            ),
                            TextButton.icon(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Certificate Info'),
                                    content: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('QR ID: ${certificate.qrId}'),
                                        const SizedBox(height: 8),
                                        Text('File Size: ${(certificate.fileSize / 1024).toStringAsFixed(1)} KB'),
                                        const SizedBox(height: 8),
                                        const Text('This certificate contains an embedded QR code for verification.'),
                                      ],
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.of(context).pop(),
                                        child: const Text('OK'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              icon: const Icon(Icons.info_outline),
                              label: const Text('Info'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _getTypeColor(CertificateType type) {
    switch (type) {
      case CertificateType.courseCompletion:
        return AppColors.primary;
      case CertificateType.degree:
        return AppColors.secondary;
      case CertificateType.paperPublication:
        return AppColors.accent;
      case CertificateType.internship:
        return AppColors.success;
      case CertificateType.patent:
        return AppColors.warning;
    }
  }

  IconData _getTypeIcon(CertificateType type) {
    switch (type) {
      case CertificateType.courseCompletion:
        return Icons.school;
      case CertificateType.degree:
        return Icons.school_outlined;
      case CertificateType.paperPublication:
        return Icons.article;
      case CertificateType.internship:
        return Icons.work;
      case CertificateType.patent:
        return Icons.lightbulb;
    }
  }
}