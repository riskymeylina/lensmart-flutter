//lib/screens/profile/edit_profile_page.dart
import 'package:flutter/material.dart';
import 'dart:convert';
import '../../services/auth_service.dart'; 

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({Key? key}) : super(key: key);

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  // 1. Inisialisasi Service & Controllers
  final AuthService _authService = AuthService();
  
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final locationController = TextEditingController();

  bool _isLoading = true;
  static const Color creamColor = Color(0xFFFDD096);

  @override
  void initState() {
    super.initState();
    _prefillData(); 
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    locationController.dispose();
    super.dispose();
  }

  // 2. MENGAMBIL DATA AWAL (Lokal & Server)
  Future<void> _prefillData() async {
    setState(() => _isLoading = true);
    
    // Ambil data dari penyimpanan lokal terlebih dahulu untuk kecepatan UI
    final savedName = await _authService.getName();
    final savedEmail = await _authService.getEmail(); // Pastikan method ini ada di AuthService
    
    setState(() {
      nameController.text = savedName ?? "";
      emailController.text = savedEmail ?? "";
      phoneController.text = ""; // Sesuai permintaan: kosongkan
      locationController.text = ""; // Sesuai permintaan: kosongkan
    });

    // Coba sinkronisasi data terbaru dari server (via Service)
    try {
      final response = await _authService.getUserProfile();
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          if (data['name'] != null) nameController.text = data['name'];
          if (data['email'] != null) emailController.text = data['email'];
          if (data['phone'] != null) phoneController.text = data['phone'];
          if (data['location'] != null) locationController.text = data['location'];
        });
      }
    } catch (e) {
      debugPrint("Gagal sinkron server: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // 3. UPDATE PROFIL
  Future<void> _updateProfile() async {
    if (nameController.text.isEmpty || emailController.text.isEmpty) {
      _showSnackBar("Nama dan Email tidak boleh kosong");
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      final response = await _authService.updateProfile(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        location: locationController.text.trim(),
      );

      if (response.statusCode == 200) {
        // Simpan data terbaru ke lokal agar Home & Profile Page terupdate
        await _authService.updateLocalUser(
          nameController.text.trim(), 
          emailController.text.trim()
        );

        if (!mounted) return;
        _showSnackBar("Profile Updated Successfully!");
        Navigator.pop(context); // Kembali ke ProfilePage
      } else {
        final data = jsonDecode(response.body);
        _showSnackBar(data['message'] ?? "Update Failed");
      }
    } catch (e) {
      _showSnackBar("Koneksi Error: Gagal menghubungi server");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Edit Profile', 
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontFamily: 'TomatoGrotesk')),
        centerTitle: true,
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator(color: creamColor))
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        // Profile Picture Section
                        Center(
                          child: Stack(
                            children: [
                              const CircleAvatar(
                                radius: 60,
                                backgroundImage: AssetImage('assets/images/verify.png'),
                                backgroundColor: Colors.transparent,
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(color: creamColor, shape: BoxShape.circle),
                                  child: const Icon(Icons.edit, size: 18, color: Colors.black),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),

                        _buildLabel("Full Name"),
                        _buildTextField(nameController, "Your Name"), 
                        
                        _buildLabel("Mobile Number"),
                        _buildTextField(phoneController, "Your Phone Number", keyboardType: TextInputType.phone), 
                        
                        _buildLabel("Email"),
                        _buildTextField(emailController, "Your Email", keyboardType: TextInputType.emailAddress), 
                        
                        _buildLabel("Location"),
                        _buildTextField(locationController, "Your Location"),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),

                // Update Button
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 30),
                  child: SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: creamColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        elevation: 0,
                      ),
                      onPressed: _isLoading ? null : _updateProfile,
                      child: const Text('Update Profile', 
                        style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(text, 
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87, fontFamily: 'TomatoGrotesk')),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, {TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hint, 
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: creamColor, width: 2),
          ),
        ),
      ),
    );
  }
}