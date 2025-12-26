// lib/screens/auth/register_screen.dart
import 'package:flutter/material.dart';
import 'dart:convert';
import '../../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthService _authService = AuthService();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();

  bool _isLoading = false;
  static const Color creamColor = Color(0xFFFDD096);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_nameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passController.text.isEmpty) {
      _showSnackBar('Semua field wajib diisi');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await _authService.registerUser(
        _nameController.text.trim(),
        _emailController.text.trim(),
        _passController.text,
      );

      final data = jsonDecode(response.body);

      // Sukses register (biasanya 200 atau 201)
      if (response.statusCode == 200 || response.statusCode == 201) {
        await _authService.saveSession(
          data,
          _nameController.text.trim(),
          _emailController.text.trim(),
        );

        if (!mounted) return;
        _showSnackBar('Registrasi Berhasil! Selamat datang');
        Navigator.pushReplacementNamed(context, '/home');
        return;
      }

      // Error dari server (misal validation Laravel 422)
      String errorMessage = 'Gagal Registrasi';

      if (data['message'] != null) {
        errorMessage = data['message'];
      }

      // Jika ada error detail dari validation Laravel
      if (data['errors'] is Map) {
        final errors = data['errors'] as Map<String, dynamic>;
        errorMessage = errors.values.first[0]; // Ambil error pertama
      }

      if (!mounted) return;
      _showSnackBar(errorMessage);

    } catch (e) {
      if (!mounted) return;
      _showSnackBar('Tidak dapat terhubung ke server. Periksa koneksi internet atau URL API');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: message.contains('Berhasil') ? Colors.green : Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Stack(
            children: [
              SizedBox(
                height: height * 0.35,
                width: double.infinity,
                child: Image.asset(
                  'assets/images/create.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: Colors.grey[200]),
                ),
              ),

              Positioned(
                top: 20,
                left: 16,
                child: CircleAvatar(
                  backgroundColor: Colors.white.withOpacity(0.9),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),

              Column(
                children: [
                  SizedBox(height: height * 0.30),
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
                    child: Container(
                      width: double.infinity,
                      color: Colors.white,
                      padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Create Your Account',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'TomatoGrotesk',
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "Welcome! Please fill in the details below",
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 15,
                              fontFamily: 'TomatoGrotesk',
                            ),
                          ),
                          const SizedBox(height: 32),

                          _buildLabel('Full Name', isRequired: true),
                          const SizedBox(height: 10),
                          _buildTextField(_nameController, hint: ''),
                          const SizedBox(height: 20),

                          _buildLabel('Email Address', isRequired: true),
                          const SizedBox(height: 10),
                          _buildTextField(_emailController, hint: '', keyboardType: TextInputType.emailAddress),
                          const SizedBox(height: 20),

                          _buildLabel('Password', isRequired: true),
                          const SizedBox(height: 10),
                          _buildTextField(_passController, hint: '', isPassword: true),
                          const SizedBox(height: 40),

                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _register,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: creamColor,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                                    )
                                  : const Text(
                                      'Sign Up',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                        fontFamily: 'TomatoGrotesk',
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 30),

                          Center(
                            child: TextButton(
                              onPressed: () => Navigator.pushNamed(context, '/login'),
                              child: RichText(
                                text: const TextSpan(
                                  style: TextStyle(color: Colors.black87, fontSize: 15, fontFamily: 'TomatoGrotesk'),
                                  children: [
                                    TextSpan(text: 'Already have an account? '),
                                    TextSpan(
                                      text: 'Sign In',
                                      style: TextStyle(
                                        color: creamColor,
                                        fontWeight: FontWeight.bold,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          SizedBox(height: MediaQuery.of(context).padding.bottom + 20),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text, {bool isRequired = false}) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(fontFamily: 'TomatoGrotesk', fontSize: 14, color: Colors.black87),
        children: [
          TextSpan(text: text),
          if (isRequired) const TextSpan(text: ' *', style: TextStyle(color: Colors.red)),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, {required String hint, bool isPassword = false, TextInputType keyboardType = TextInputType.text}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: keyboardType,
      style: const TextStyle(fontFamily: 'TomatoGrotesk'),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontFamily: 'TomatoGrotesk'),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: const BorderSide(color: creamColor, width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      ),
    );
  }
}