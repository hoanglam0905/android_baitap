import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/user.dart';
import '../services/database_service.dart';
import '../services/email_service.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _studentIdController = TextEditingController();
  final _fullNameController = TextEditingController();
  
  String? _selectedGender;
  final List<String> _genders = ['Nam', 'Nữ', 'Khác'];
  
  bool _obscurePassword = true;
  bool _isLoading = false;
  final _dbService = DatabaseService();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _studentIdController.dispose();
    _fullNameController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final studentId = _studentIdController.text.trim();
    final fullName = _fullNameController.text.trim();
    final gender = _selectedGender!;

    try {
      // 1. Check if email already exists
      final existingUser = await _dbService.getUserByEmail(email);

      if (!mounted) return;

      if (existingUser != null) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Email này đã được đăng ký. Vui lòng nhập email khác!'),
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }

      // 2. Save user to SQLite
      final newUser = User(
        email: email,
        password: password,
        studentId: studentId,
        fullName: fullName,
        gender: gender,
      );

      await _dbService.registerUser(newUser);

      // 3. Send automatic welcome email via SMTP
      // This will take a few seconds, during which the loading indicator will remain visible
      final emailSent = await EmailService.sendWelcomeEmail(email, fullName);

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      if (emailSent) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đăng ký thành công! Email chào mừng đã được gửi đến $email'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 4),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đăng ký thành công! (Không thể gửi email chào mừng do cấu hình SMTP chưa đúng)'),
            backgroundColor: Colors.orangeAccent,
            duration: const Duration(seconds: 4),
          ),
        );
      }

      // Return to Login screen
      Navigator.of(context).pop();

    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã xảy ra lỗi: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 450),
              decoration: BoxDecoration(
                color: AppConstants.itemColor,
                borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header Logo & Title
                    _buildLogoHeader(),
                    const SizedBox(height: 16),
                    const Text(
                      'Đăng Ký',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.iconColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    // Email Field
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        prefixIcon: const FaIcon(
                          FontAwesomeIcons.envelope,
                          color: AppConstants.iconColor,
                          size: 18,
                        ),
                        hintText: 'Nhập email của bạn',
                        labelText: 'Email',
                        labelStyle: const TextStyle(color: AppConstants.iconColor),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                          borderSide: const BorderSide(color: AppConstants.buttonColor, width: 2.0),
                        ),
                      ),
                      validator: Validators.validateEmail,
                    ),
                    const SizedBox(height: 16),
                    // Password Field
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        prefixIcon: const FaIcon(
                          FontAwesomeIcons.lock,
                          color: AppConstants.iconColor,
                          size: 18,
                        ),
                        suffixIcon: IconButton(
                          icon: FaIcon(
                            _obscurePassword ? FontAwesomeIcons.eyeSlash : FontAwesomeIcons.eye,
                            color: AppConstants.iconColor,
                            size: 18,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        hintText: 'Nhập mật khẩu (tối thiểu 6 ký tự)',
                        labelText: 'Mật khẩu',
                        labelStyle: const TextStyle(color: AppConstants.iconColor),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                          borderSide: const BorderSide(color: AppConstants.buttonColor, width: 2.0),
                        ),
                      ),
                      validator: Validators.validatePassword,
                    ),
                    const SizedBox(height: 16),
                    // Student ID Field
                    TextFormField(
                      controller: _studentIdController,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        prefixIcon: const FaIcon(
                          FontAwesomeIcons.idCard,
                          color: AppConstants.iconColor,
                          size: 18,
                        ),
                        hintText: 'Nhập mã sinh viên',
                        labelText: 'Mã sinh viên',
                        labelStyle: const TextStyle(color: AppConstants.iconColor),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                          borderSide: const BorderSide(color: AppConstants.buttonColor, width: 2.0),
                        ),
                      ),
                      validator: (value) => Validators.validateRequired(value, 'Mã sinh viên'),
                    ),
                    const SizedBox(height: 16),
                    // Full Name Field
                    TextFormField(
                      controller: _fullNameController,
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        prefixIcon: const FaIcon(
                          FontAwesomeIcons.user,
                          color: AppConstants.iconColor,
                          size: 18,
                        ),
                        hintText: 'Nhập họ và tên',
                        labelText: 'Họ và tên',
                        labelStyle: const TextStyle(color: AppConstants.iconColor),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                          borderSide: const BorderSide(color: AppConstants.buttonColor, width: 2.0),
                        ),
                      ),
                      validator: (value) => Validators.validateRequired(value, 'Họ và tên'),
                    ),
                    const SizedBox(height: 16),
                    // Gender Dropdown Field
                    DropdownButtonFormField<String>(
                      value: _selectedGender,
                      decoration: InputDecoration(
                        prefixIcon: const FaIcon(
                          FontAwesomeIcons.venusMars,
                          color: AppConstants.iconColor,
                          size: 18,
                        ),
                        labelText: 'Giới tính',
                        labelStyle: const TextStyle(color: AppConstants.iconColor),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                          borderSide: const BorderSide(color: AppConstants.buttonColor, width: 2.0),
                        ),
                      ),
                      items: _genders.map((String gender) {
                        return DropdownMenuItem<String>(
                          value: gender,
                          child: Text(gender),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedGender = newValue;
                        });
                      },
                      validator: Validators.validateGender,
                    ),
                    const SizedBox(height: 28),
                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _handleRegister,
                        icon: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const FaIcon(FontAwesomeIcons.userPlus, color: Colors.white, size: 18),
                        label: Text(
                          _isLoading ? 'Đang đăng ký...' : 'Đăng Ký',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstants.buttonColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                          ),
                          elevation: 2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Back to Login Link
                    TextButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const FaIcon(FontAwesomeIcons.rightToBracket, size: 14, color: AppConstants.iconColor),
                      label: const Text(
                        'Đã có tài khoản? Đăng nhập',
                        style: TextStyle(color: AppConstants.iconColor, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoHeader() {
    return Container(
      height: 90,
      width: double.infinity,
      alignment: Alignment.center,
      child: Image.network(
        AppConstants.logoUrl,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(
            child: SizedBox(
              width: 30,
              height: 30,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(AppConstants.buttonColor),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const FaIcon(FontAwesomeIcons.university, size: 36, color: AppConstants.iconColor),
              const SizedBox(height: 4),
              Text(
                'UTC2 PHÂN HIỆU TP.HCM',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: AppConstants.iconColor.withOpacity(0.8),
                  letterSpacing: 1.0,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
