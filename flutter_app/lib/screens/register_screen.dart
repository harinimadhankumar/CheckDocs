import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user.dart';
import '../utils/constants.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _secretKeyController = TextEditingController();

  UserRole _selectedRole = UserRole.student;
  bool _isLoading = false;
  String _message = '';
  bool _isError = false;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _message = '';
      _isError = false;
    });

    final result = await AuthService.register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      role: _selectedRole,
      secretKey: (_selectedRole == UserRole.admin || _selectedRole == UserRole.employer)
          ? _secretKeyController.text.trim()
          : null,
    );

    setState(() {
      _isLoading = false;
      _message = result['message'];
      _isError = !result['success'];
    });

    if (result['success'] && mounted) {
      // Show success message and navigate back to login
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF3B82F6),
              Color(0xFF1D4ED8),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Card(
                elevation: 8,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Title
                        Text(
                          'Create Account',
                          style: AppTextStyles.heading2,
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          'Join CheckDocs Platform',
                          style: AppTextStyles.body2,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.xl),

                        // Name field
                        TextFormField(
                          controller: _nameController,
                          enabled: !_isLoading,
                          decoration: const InputDecoration(
                            labelText: 'Full Name',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Email field
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          enabled: !_isLoading,
                          decoration: const InputDecoration(
                            labelText: 'Email Address',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your email';
                            }
                            if (!value.contains('@')) {
                              return 'Please enter a valid email';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Password field
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          enabled: !_isLoading,
                          decoration: const InputDecoration(
                            labelText: 'Password',
                            prefixIcon: Icon(Icons.lock_outline),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter a password';
                            }
                            if (value.length < 6) {
                              return 'Password must be at least 6 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Role selection
                        Text(
                          'Select Role',
                          style: AppTextStyles.body1.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ...UserRole.values.map((role) => RadioListTile<UserRole>(
                          title: Text(role.toString().split('.').last.toUpperCase()),
                          subtitle: Text(_getRoleDescription(role)),
                          value: role,
                          groupValue: _selectedRole,
                          onChanged: _isLoading ? null : (value) {
                            setState(() {
                              _selectedRole = value!;
                            });
                          },
                        )),
                        const SizedBox(height: AppSpacing.md),

                        // Secret key field (for admin and employer)
                        if (_selectedRole == UserRole.admin || _selectedRole == UserRole.employer) ...[
                          TextFormField(
                            controller: _secretKeyController,
                            enabled: !_isLoading,
                            decoration: InputDecoration(
                              labelText: _selectedRole == UserRole.admin ? 'Admin Secret Key' : 'Employer Secret Key',
                              prefixIcon: const Icon(Icons.lock_outline),
                              hintText: _selectedRole == UserRole.admin ? 'Enter admin secret key' : 'Enter employer secret key',
                            ),
                            validator: (value) {
                              if ((_selectedRole == UserRole.admin || _selectedRole == UserRole.employer) &&
                                  (value == null || value.isEmpty)) {
                                return _selectedRole == UserRole.admin
                                    ? 'Admin secret key is required'
                                    : 'Employer secret key is required';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],

                        // Register button
                        ElevatedButton(
                          onPressed: _isLoading ? null : _register,
                          child: _isLoading
                              ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                              : const Text('Register'),
                        ),

                        // Message display
                        if (_message.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: _isError ? AppColors.error.withOpacity(0.1) : AppColors.success.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _isError ? AppColors.error : AppColors.success,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              _message,
                              style: TextStyle(
                                color: _isError ? AppColors.error : AppColors.success,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],

                        const SizedBox(height: AppSpacing.lg),

                        // Secret key info
                        if (_selectedRole == UserRole.admin || _selectedRole == UserRole.employer) ...[
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedRole == UserRole.admin ? 'Admin Secret Key:' : 'Employer Secret Key:',
                                  style: AppTextStyles.caption.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  _selectedRole == UserRole.admin ? 'TOPSECRET123' : 'EMPLOYERKEY123',
                                  style: AppTextStyles.caption,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _getRoleDescription(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'Upload and manage certificates';
      case UserRole.student:
        return 'View and download your certificates';
      case UserRole.employer:
        return 'Verify certificates via QR or search';
      default:
        return 'Unknown role';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _secretKeyController.dispose();
    super.dispose();
  }
}