import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:typed_data';
import '../services/api_service.dart';
import '../models/certificate.dart';
import '../utils/constants.dart';

class CertificateUploadScreen extends StatefulWidget {
  const CertificateUploadScreen({super.key});

  @override
  State<CertificateUploadScreen> createState() => _CertificateUploadScreenState();
}

class _CertificateUploadScreenState extends State<CertificateUploadScreen> {
  CertificateType? _selectedType;
  final _formKey = GlobalKey<FormState>();
  final _studentNameController = TextEditingController();
  final _studentEmailController = TextEditingController();
  final _certificateIdController = TextEditingController();

  // Type-specific controllers
  final _courseNameController = TextEditingController();
  final _degreeNameController = TextEditingController();
  final _universityController = TextEditingController();
  final _paperTitleController = TextEditingController();
  final _journalNameController = TextEditingController();
  final _doiController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _internshipRoleController = TextEditingController();
  final _durationController = TextEditingController();
  final _patentTitleController = TextEditingController();
  final _patentNumberController = TextEditingController();
  final _issuingAuthorityController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  PlatformFile? _selectedFile;
  Uint8List? _fileBytes;
  bool _isUploading = false;
  String _message = '';
  bool _isError = false;

  Future<void> _selectFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        final bytes = await file.xFile.readAsBytes();

        setState(() {
          _selectedFile = file;
          _fileBytes = bytes;
          _message = '';
          _isError = false;
        });
      }
    } catch (e) {
      setState(() {
        _message = 'Error selecting file: ${e.toString()}';
        _isError = true;
      });
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _uploadCertificate() async {
    if (_selectedType == null) {
      setState(() {
        _message = 'Please select a certificate type';
        _isError = true;
      });
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    if (_selectedFile == null || _fileBytes == null) {
      setState(() {
        _message = 'Please select a PDF file';
        _isError = true;
      });
      return;
    }

    setState(() {
      _isUploading = true;
      _message = '';
      _isError = false;
    });

    // Prepare type-specific fields
    Map<String, String> typeSpecificFields = {};
    switch (_selectedType!) {
      case CertificateType.courseCompletion:
        typeSpecificFields['courseName'] = _courseNameController.text.trim();
        break;
      case CertificateType.degree:
        typeSpecificFields['degreeName'] = _degreeNameController.text.trim();
        typeSpecificFields['university'] = _universityController.text.trim();
        break;
      case CertificateType.paperPublication:
        typeSpecificFields['paperTitle'] = _paperTitleController.text.trim();
        typeSpecificFields['journalName'] = _journalNameController.text.trim();
        typeSpecificFields['doi'] = _doiController.text.trim();
        break;
      case CertificateType.internship:
        typeSpecificFields['companyName'] = _companyNameController.text.trim();
        typeSpecificFields['internshipRole'] = _internshipRoleController.text.trim();
        typeSpecificFields['duration'] = _durationController.text.trim();
        break;
      case CertificateType.patent:
        typeSpecificFields['patentTitle'] = _patentTitleController.text.trim();
        typeSpecificFields['patentNumber'] = _patentNumberController.text.trim();
        typeSpecificFields['issuingAuthority'] = _issuingAuthorityController.text.trim();
        break;
    }

    final result = await ApiService.uploadCertificate(
      studentName: _studentNameController.text.trim(),
      studentEmail: _studentEmailController.text.trim(),
      certificateId: _certificateIdController.text.trim(),
      certificateType: _selectedType!,
      issueDate: _selectedDate,
      filePath: _selectedFile!.name,
      fileBytes: _fileBytes!,
      fileName: _selectedFile!.name,
      typeSpecificFields: typeSpecificFields,
    );

    setState(() {
      _isUploading = false;
      _message = result['message'];
      _isError = !result['success'];
    });

    if (result['success'] && mounted) {
      // Clear form after successful upload
      _clearForm();

      // Show success message and go back immediately
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    }
  }

  void _clearForm() {
    _formKey.currentState!.reset();
    _studentNameController.clear();
    _studentEmailController.clear();
    _certificateIdController.clear();
    _courseNameController.clear();
    _degreeNameController.clear();
    _universityController.clear();
    _paperTitleController.clear();
    _journalNameController.clear();
    _doiController.clear();
    _companyNameController.clear();
    _internshipRoleController.clear();
    _durationController.clear();
    _patentTitleController.clear();
    _patentNumberController.clear();
    _issuingAuthorityController.clear();
    setState(() {
      _selectedType = null;
      _selectedFile = null;
      _fileBytes = null;
      _selectedDate = DateTime.now();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedType == null) {
      return _buildTypeSelectionScreen();
    } else {
      return _buildUploadFormScreen();
    }
  }

  Widget _buildTypeSelectionScreen() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Certificate Type'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    Icon(
                      Icons.category,
                      size: 48,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Choose Certificate Type',
                      style: AppTextStyles.heading2,
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      'Select the type of certificate you want to upload',
                      style: AppTextStyles.body2,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Certificate type options
            _CertificateTypeCard(
              icon: Icons.school,
              title: 'Course Completion Certificate',
              description: 'Academic course completion certificates',
              color: AppColors.primary,
              onTap: () => setState(() => _selectedType = CertificateType.courseCompletion),
            ),
            const SizedBox(height: AppSpacing.md),

            _CertificateTypeCard(
              icon: Icons.school_outlined,
              title: 'Degree Certificate',
              description: 'University degree and diploma certificates',
              color: AppColors.secondary,
              onTap: () => setState(() => _selectedType = CertificateType.degree),
            ),
            const SizedBox(height: AppSpacing.md),

            _CertificateTypeCard(
              icon: Icons.article,
              title: 'Paper Publication Certificate',
              description: 'Research paper and journal publications',
              color: AppColors.accent,
              onTap: () => setState(() => _selectedType = CertificateType.paperPublication),
            ),
            const SizedBox(height: AppSpacing.md),

            _CertificateTypeCard(
              icon: Icons.work,
              title: 'Internship Certificate',
              description: 'Internship and work experience certificates',
              color: AppColors.success,
              onTap: () => setState(() => _selectedType = CertificateType.internship),
            ),
            const SizedBox(height: AppSpacing.md),

            _CertificateTypeCard(
              icon: Icons.lightbulb,
              title: 'Patent Certificate',
              description: 'Patent and intellectual property certificates',
              color: AppColors.warning,
              onTap: () => setState(() => _selectedType = CertificateType.patent),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadFormScreen() {
    return Scaffold(
      appBar: AppBar(
        title: Text('Upload ${_getTypeDisplayName(_selectedType!)}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => setState(() => _selectedType = null),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header with type
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    children: [
                      Icon(
                        _getTypeIcon(_selectedType!),
                        size: 32,
                        color: _getTypeColor(_selectedType!),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getTypeDisplayName(_selectedType!),
                              style: AppTextStyles.heading3,
                            ),
                            Text(
                              'Fill in the details and upload the PDF',
                              style: AppTextStyles.body2,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Common fields
              _buildCommonFields(),
              const SizedBox(height: AppSpacing.lg),

              // Type-specific fields
              _buildTypeSpecificFields(),
              const SizedBox(height: AppSpacing.lg),

              // File upload
              _buildFileUploadSection(),
              const SizedBox(height: AppSpacing.lg),

              // Upload button
              ElevatedButton(
                onPressed: _isUploading ? null : _uploadCertificate,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  backgroundColor: _getTypeColor(_selectedType!),
                ),
                child: _isUploading
                    ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    const Text('Uploading & Processing...'),
                  ],
                )
                    : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.upload),
                    const SizedBox(width: AppSpacing.sm),
                    const Text('Upload Certificate'),
                  ],
                ),
              ),

              // Message display
              if (_message.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: _isError
                        ? AppColors.error.withOpacity(0.1)
                        : AppColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _isError ? AppColors.error : AppColors.success,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _isError ? Icons.error : Icons.check_circle,
                        color: _isError ? AppColors.error : AppColors.success,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          _message,
                          style: TextStyle(
                            color: _isError ? AppColors.error : AppColors.success,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCommonFields() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Student Details',
              style: AppTextStyles.heading3,
            ),
            const SizedBox(height: AppSpacing.md),

            TextFormField(
              controller: _studentNameController,
              enabled: !_isUploading,
              decoration: const InputDecoration(
                labelText: 'Student Name',
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter student name';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),

            TextFormField(
              controller: _studentEmailController,
              keyboardType: TextInputType.emailAddress,
              enabled: !_isUploading,
              decoration: const InputDecoration(
                labelText: 'Student Email',
                prefixIcon: Icon(Icons.email),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter student email';
                }
                if (!value.contains('@')) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),

            TextFormField(
              controller: _certificateIdController,
              enabled: !_isUploading,
              decoration: const InputDecoration(
                labelText: 'Certificate Number',
                prefixIcon: Icon(Icons.numbers),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter certificate number';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),

            InkWell(
              onTap: _isUploading ? null : _selectDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Issue Date',
                  prefixIcon: Icon(Icons.date_range),
                ),
                child: Text(
                  '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                  style: AppTextStyles.body1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeSpecificFields() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_getTypeDisplayName(_selectedType!)} Details',
              style: AppTextStyles.heading3,
            ),
            const SizedBox(height: AppSpacing.md),
            ..._getTypeSpecificFields(),
          ],
        ),
      ),
    );
  }

  List<Widget> _getTypeSpecificFields() {
    switch (_selectedType!) {
      case CertificateType.courseCompletion:
        return [
          TextFormField(
            controller: _courseNameController,
            enabled: !_isUploading,
            decoration: const InputDecoration(
              labelText: 'Course Name',
              prefixIcon: Icon(Icons.book),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter course name';
              }
              return null;
            },
          ),
        ];

      case CertificateType.degree:
        return [
          TextFormField(
            controller: _degreeNameController,
            enabled: !_isUploading,
            decoration: const InputDecoration(
              labelText: 'Degree Name',
              prefixIcon: Icon(Icons.school),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter degree name';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _universityController,
            enabled: !_isUploading,
            decoration: const InputDecoration(
              labelText: 'University / Institution',
              prefixIcon: Icon(Icons.account_balance),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter university/institution';
              }
              return null;
            },
          ),
        ];

      case CertificateType.paperPublication:
        return [
          TextFormField(
            controller: _paperTitleController,
            enabled: !_isUploading,
            decoration: const InputDecoration(
              labelText: 'Paper Title',
              prefixIcon: Icon(Icons.article),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter paper title';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _journalNameController,
            enabled: !_isUploading,
            decoration: const InputDecoration(
              labelText: 'Journal / Conference Name',
              prefixIcon: Icon(Icons.library_books),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter journal/conference name';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _doiController,
            enabled: !_isUploading,
            decoration: const InputDecoration(
              labelText: 'DOI / Publication ID',
              prefixIcon: Icon(Icons.link),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter DOI/Publication ID';
              }
              return null;
            },
          ),
        ];

      case CertificateType.internship:
        return [
          TextFormField(
            controller: _companyNameController,
            enabled: !_isUploading,
            decoration: const InputDecoration(
              labelText: 'Company Name',
              prefixIcon: Icon(Icons.business),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter company name';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _internshipRoleController,
            enabled: !_isUploading,
            decoration: const InputDecoration(
              labelText: 'Internship Role',
              prefixIcon: Icon(Icons.work),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter internship role';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _durationController,
            enabled: !_isUploading,
            decoration: const InputDecoration(
              labelText: 'Duration',
              prefixIcon: Icon(Icons.schedule),
              hintText: 'e.g., 3 months, 6 weeks',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter duration';
              }
              return null;
            },
          ),
        ];

      case CertificateType.patent:
        return [
          TextFormField(
            controller: _patentTitleController,
            enabled: !_isUploading,
            decoration: const InputDecoration(
              labelText: 'Patent Title',
              prefixIcon: Icon(Icons.lightbulb),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter patent title';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _patentNumberController,
            enabled: !_isUploading,
            decoration: const InputDecoration(
              labelText: 'Patent Number',
              prefixIcon: Icon(Icons.confirmation_number),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter patent number';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _issuingAuthorityController,
            enabled: !_isUploading,
            decoration: const InputDecoration(
              labelText: 'Issuing Authority',
              prefixIcon: Icon(Icons.gavel),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter issuing authority';
              }
              return null;
            },
          ),
        ];

      default:
        return [];
    }
  }

  Widget _buildFileUploadSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Certificate File',
              style: AppTextStyles.heading3,
            ),
            const SizedBox(height: AppSpacing.md),

            InkWell(
              onTap: _isUploading ? null : _selectFile,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _selectedFile != null
                        ? AppColors.success
                        : AppColors.border,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: _selectedFile != null
                      ? AppColors.success.withOpacity(0.05)
                      : AppColors.background,
                ),
                child: Column(
                  children: [
                    Icon(
                      _selectedFile != null
                          ? Icons.check_circle
                          : Icons.upload_file,
                      size: 48,
                      color: _selectedFile != null
                          ? AppColors.success
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      _selectedFile != null
                          ? 'File Selected: ${_selectedFile!.name}'
                          : 'Tap to select PDF file',
                      style: AppTextStyles.body1.copyWith(
                        color: _selectedFile != null
                            ? AppColors.success
                            : AppColors.textSecondary,
                        fontWeight: _selectedFile != null
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (_selectedFile != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Size: ${(_selectedFile!.size / 1024 / 1024).toStringAsFixed(2)} MB',
                        style: AppTextStyles.caption,
                      ),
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

  String _getTypeDisplayName(CertificateType type) {
    switch (type) {
      case CertificateType.courseCompletion:
        return 'Course Completion Certificate';
      case CertificateType.degree:
        return 'Degree Certificate';
      case CertificateType.paperPublication:
        return 'Paper Publication Certificate';
      case CertificateType.internship:
        return 'Internship Certificate';
      case CertificateType.patent:
        return 'Patent Certificate';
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

  @override
  void dispose() {
    _studentNameController.dispose();
    _studentEmailController.dispose();
    _certificateIdController.dispose();
    _courseNameController.dispose();
    _degreeNameController.dispose();
    _universityController.dispose();
    _paperTitleController.dispose();
    _journalNameController.dispose();
    _doiController.dispose();
    _companyNameController.dispose();
    _internshipRoleController.dispose();
    _durationController.dispose();
    _patentTitleController.dispose();
    _patentNumberController.dispose();
    _issuingAuthorityController.dispose();
    super.dispose();
  }
}

class _CertificateTypeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final VoidCallback onTap;

  const _CertificateTypeCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: color.withOpacity(0.1),
                child: Icon(
                  icon,
                  color: color,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.body1.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: AppTextStyles.body2,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: AppColors.textSecondary,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}