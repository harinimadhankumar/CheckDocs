/*
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../models/user.dart';
import '../models/certificate.dart';
import '../utils/constants.dart';
import 'certificate_upload_screen.dart';
import 'login_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  User? _currentUser;
  List<Certificate> _certificates = [];
  bool _isLoading = true;

  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      _currentUser = await AuthService.getCurrentUser();
      final result = await ApiService.getAllCertificates();
      if (result['success'] == true) {
        _certificates = (result['certificates'] as List?)
            ?.map((e) => Certificate.fromJson(e))
            .toList() ??
            [];
      } else {
        _certificates = [];
        print('Failed to load certificates: ${result['message']}');
      }
    } catch (e) {
      print('Error loading admin data: $e');
      _certificates = [];
    }
    setState(() => _isLoading = false);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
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
                        backgroundColor: AppColors.primary,
                        child: Text(
                          _currentUser?.name.substring(0, 1).toUpperCase() ??
                              'A',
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
                              'Welcome, ${_currentUser?.name ?? 'Admin'}!',
                              style: AppTextStyles.heading3,
                            ),
                            Text(
                              _currentUser?.email ?? '',
                              style: AppTextStyles.body2,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _currentUser?.role?.toString() ?? 'ADMIN',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.primary,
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

              // Statistics row
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      title: 'Total Certificates',
                      value: _certificates.length.toString(),
                      icon: Icons.description,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _StatCard(
                      title: 'Active',
                      value: _certificates
                          .where((c) => c.isActive)
                          .length
                          .toString(),
                      icon: Icons.check_circle,
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context)
                            .push(
                          MaterialPageRoute(
                            builder: (context) =>
                            const CertificateUploadScreen(),
                          ),
                        )
                            .then((_) async {
                          await _loadData(); // reload after upload
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Dashboard updated!'),
                                backgroundColor: AppColors.success,
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        });
                      },
                      icon: const Icon(Icons.upload_file),
                      label: const Text('Upload Certificate'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(AppSpacing.md),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Recent Certificates header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recent Certificates',
                      style: AppTextStyles.heading3),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => AllCertificatesScreen(
                              certificates: _certificates),
                        ),
                      );
                    },
                    child: const Text('View All'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Certificates list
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
                          'No certificates uploaded yet',
                          style: AppTextStyles.body1,
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          'Upload your first certificate to get started',
                          style: AppTextStyles.body2,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else
                ..._certificates.take(5).map(
                      (certificate) => Card(
                    margin:
                    const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                        AppColors.primary.withOpacity(0.1),
                        child: Icon(
                          Icons.description,
                          color: AppColors.primary,
                        ),
                      ),
                      title: Text(certificate.studentName),
                      subtitle: Text(
                          '${certificate.getDisplayName()}\nCert ID: ${certificate.certificateId}'),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: certificate.isActive
                                  ? AppColors.success.withOpacity(0.1)
                                  : AppColors.error.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              certificate.isActive
                                  ? 'Active'
                                  : 'Inactive',
                              style: AppTextStyles.caption.copyWith(
                                color: certificate.isActive
                                    ? AppColors.success
                                    : AppColors.error,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _dateFormat
                                .format(certificate.createdAt),
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                      isThreeLine: true,
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

// Stat card widget
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(title, style: AppTextStyles.body2),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: AppTextStyles.heading2.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// All Certificates Screen
class AllCertificatesScreen extends StatelessWidget {
  final List<Certificate> certificates;
  const AllCertificatesScreen({required this.certificates});

  @override
  Widget build(BuildContext context) {
    final DateFormat dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss');

    return Scaffold(
      appBar: AppBar(title: const Text('All Certificates')),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: certificates.length,
        itemBuilder: (context, index) {
          final certificate = certificates[index];
          return Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: certificate.certificateType != null
                            ? _getTypeColor(certificate.certificateType)
                            .withOpacity(0.1)
                            : AppColors.primary.withOpacity(0.1),
                        child: Icon(
                          certificate.certificateType != null
                              ? _getTypeIcon(certificate.certificateType)
                              : Icons.description,
                          color: certificate.certificateType != null
                              ? _getTypeColor(certificate.certificateType)
                              : AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(certificate.getDisplayName(),
                                style: AppTextStyles.heading3),
                            Text('Certificate ID: ${certificate.certificateId}',
                                style: AppTextStyles.body2),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: certificate.isActive
                              ? AppColors.success.withOpacity(0.1)
                              : AppColors.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          certificate.isActive ? 'Active' : 'Inactive',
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
                  Text('Student: ${certificate.studentName}',
                      style: AppTextStyles.body1),
                  Text('Email: ${certificate.studentEmail}',
                      style: AppTextStyles.body2),
                  Text(
                      'Issue Date: ${dateFormat.format(certificate.issueDate)}',
                      style: AppTextStyles.body2),
                  Text('Uploaded By: ${certificate.uploadedBy}',
                      style: AppTextStyles.body2),
                  Text(
                      'Uploaded Time: ${dateFormat.format(certificate.createdAt)}',
                      style: AppTextStyles.body2),
                ],
              ),
            ),
          );
        },
      ),
    );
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
*/

import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../models/user.dart';
import '../models/certificate.dart';
import '../utils/constants.dart';
import 'certificate_upload_screen.dart';
import 'login_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  User? _currentUser;
  List<Certificate> _certificates = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _loadUserData();
    await _loadCertificates();
  }

  Future<void> _loadUserData() async {
    _currentUser = await AuthService.getCurrentUser();
    if (mounted) setState(() {});
  }

  Future<void> _loadCertificates() async {
    setState(() => _isLoading = true);

    try {
      print('Loading certificates...');
      final result = await ApiService.getAllCertificates();
      print('API result: ${result['success']}');

      if (result['success']) {
        _certificates = result['certificates'] ?? [];
        print('Loaded ${_certificates.length} certificates');
      } else {
        _certificates = [];
        print('Failed to load certificates: ${result['message']}');
      }
    } catch (e) {
      print('Error loading certificates: $e');
      _certificates = [];
    }

    if (mounted) {
      setState(() => _isLoading = false);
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
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCertificates,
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
        onRefresh: _loadCertificates,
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
                        backgroundColor: AppColors.primary,
                        child: Text(
                          _currentUser?.name.substring(0, 1).toUpperCase() ?? 'A',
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
                              'Welcome, ${_currentUser?.name ?? 'Admin'}!',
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
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'ADMIN',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.primary,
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

              // Statistics cards
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      title: 'Total Certificates',
                      value: _certificates.length.toString(),
                      icon: Icons.description,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _StatCard(
                      title: 'Active',
                      value: _certificates.where((c) => c.isActive).length.toString(),
                      icon: Icons.check_circle,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Upload button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const CertificateUploadScreen(),
                      ),
                    ).then((result) {
                      if (result == true) {
                        // Show success message
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('File Uploaded Successfully'),
                            backgroundColor: AppColors.success,
                            duration: Duration(seconds: 2),
                          ),
                        );
                        // Refresh data after successful upload
                        _loadCertificates();
                      }
                    });
                  },
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Upload Certificate'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(AppSpacing.md),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Certificates list
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Certificates',
                    style: AppTextStyles.heading3,
                  ),
                  if (_certificates.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => _AllCertificatesScreen(certificates: _certificates),
                          ),
                        );
                      },
                      child: const Text('View All'),
                    ),
                ],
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
                          'No certificates uploaded yet',
                          style: AppTextStyles.body1,
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          'Upload your first certificate to get started',
                          style: AppTextStyles.body2,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else
                ..._certificates.take(3).map((certificate) => Card(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _getTypeColor(certificate.certificateType).withOpacity(0.1),
                      child: Icon(
                        _getTypeIcon(certificate.certificateType),
                        color: _getTypeColor(certificate.certificateType),
                      ),
                    ),
                    title: Text(certificate.studentName),
                    subtitle: Text(
                      '${certificate.getDisplayName()}\nCert ID: ${certificate.certificateId}',
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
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
                            certificate.isActive ? 'Active' : 'Inactive',
                            style: AppTextStyles.caption.copyWith(
                              color: certificate.isActive
                                  ? AppColors.success
                                  : AppColors.error,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          certificate.createdAt.toString().split(' ')[0],
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                    isThreeLine: true,
                  ),
                )),
            ],
          ),
        ),
      ),
    );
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

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyles.body2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: AppTextStyles.heading2.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AllCertificatesScreen extends StatelessWidget {
  final List<Certificate> certificates;

  const _AllCertificatesScreen({required this.certificates});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Certificates'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: certificates.length,
        itemBuilder: (context, index) {
          final certificate = certificates[index];
          return Card(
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
                          certificate.isActive ? 'Active' : 'Inactive',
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
                  Text(
                    'Student: ${certificate.studentName}',
                    style: AppTextStyles.body1,
                  ),
                  Text(
                    'Email: ${certificate.studentEmail}',
                    style: AppTextStyles.body2,
                  ),
                  Text(
                    'Issue Date: ${certificate.issueDate.toString().split(' ')[0]}',
                    style: AppTextStyles.body2,
                  ),
                  Text(
                    'Uploaded By: ${certificate.uploadedBy}',
                    style: AppTextStyles.body2,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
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