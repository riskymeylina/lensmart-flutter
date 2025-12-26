//lib/services/auth_service.dart
import 'dart:convert';
import 'dart:io'; 
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

class AuthService {
  static const String tokenKey = 'auth_token'; 
  static const String nameKey = 'user_name';
  static const String emailKey = 'user_email';

  // --- HELPER UNTUK HEADER ---
  Future<Map<String, String>> _getHeaders({bool withToken = false}) async {
    Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (withToken) {
      String? token = await getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // --- GETTERS ---
  Future<String?> getName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(nameKey);
  }

  Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(emailKey);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  // --- AUTH METHODS ---
  Future<http.Response> registerUser(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/register'),
        headers: await _getHeaders(),
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': password,
        }),
      );
      return response;
    } on SocketException {
      // Menangkap error jika server tidak bisa dijangkau sama sekali
      throw Exception('Tidak dapat terhubung ke server. Pastikan URL & Koneksi benar.');
    }
  }

  Future<http.Response> loginUser(String email, String password) async {
    return await http.post(
      Uri.parse('${ApiConfig.baseUrl}/login'),
      headers: await _getHeaders(),
      body: jsonEncode({'email': email, 'password': password}),
    );
  }

  // --- PROFILE METHODS ---
  Future<http.Response> getUserProfile() async {
    return await http.get(
      Uri.parse('${ApiConfig.baseUrl}/user'),
      headers: await _getHeaders(withToken: true),
    );
  }

  Future<http.Response> updateProfile({
    required String name, 
    required String email, 
    String? phone, 
    String? location
  }) async {
    return await http.put(
      Uri.parse('${ApiConfig.baseUrl}/user/update'),
      headers: await _getHeaders(withToken: true),
      body: jsonEncode({
        'name': name,
        'email': email,
        'phone': phone,
        'location': location,
      }),
    );
  }

  // --- SESSION MANAGEMENT (DIPERBAIKI) ---
  Future<void> saveSession(Map<String, dynamic> data, String name, String email) async {
    final prefs = await SharedPreferences.getInstance();
    
    // 1. Ambil token dengan lebih teliti
    String? token = data['token']?.toString() ?? data['access_token']?.toString() ?? data['data']?['token'];
    
    if (token != null) {
      await prefs.setString(tokenKey, token);
    }

    // 2. Ambil data user dari respon backend jika ada, jika tidak pakai dari input field
    String finalName = name;
    String finalEmail = email;

    // Cek apakah data user ada di dalam object 'user' atau 'data'
    var userData = data['user'] ?? data['data'];
    if (userData != null && userData is Map) {
      finalName = userData['name']?.toString() ?? name;
      finalEmail = userData['email']?.toString() ?? email;
    }

    await prefs.setString(nameKey, finalName);
    await prefs.setString(emailKey, finalEmail);
  }

  Future<void> updateLocalUser(String name, String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(nameKey, name);
    await prefs.setString(emailKey, email);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    // Gunakan remove satu per satu agar data preferensi lain (jika ada) tidak hilang
    await prefs.remove(tokenKey);
    await prefs.remove(nameKey);
    await prefs.remove(emailKey);
  }
}