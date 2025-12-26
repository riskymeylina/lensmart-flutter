// lib/services/product_service.dart

import 'dart:convert';
import 'dart:typed_data'; // Untuk Uint8List (web-safe)
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

class ProductService {
  // Header umum dengan token autentikasi
  Future<Map<String, String>> _getHeaders({bool multipart = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? '';

    if (multipart) {
      // Untuk upload file, jangan set Content-Type (biarkan browser/server yang tentukan)
      return {
        'Accept': 'application/json',
        if (token.isNotEmpty) 'Authorization': 'Bearer $token',
      };
    }

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// Ambil daftar produk (dengan filter kategori opsional)
  Future<http.Response> getProducts({
    String? category,
    int perPage = 20,
  }) async {
    try {
      final Map<String, String> queryParams = {
        'per_page': perPage.toString(),
      };

      if (category != null && category.isNotEmpty) {
        queryParams['category'] = category;
      }

      final uri = Uri.parse('${ApiConfig.baseUrl}/products').replace(
        queryParameters: queryParams,
      );

      final headers = await _getHeaders();
      return await http.get(uri, headers: headers);
    } catch (e) {
      return http.Response('Error: $e', 500);
    }
  }

  /// Tambah produk baru (dengan gambar opsional)
  Future<http.Response> addProduct(
    Map<String, dynamic> data, {
    Uint8List? imageBytes,
    String? imageName,
  }) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/products');
      final headers = await _getHeaders(multipart: imageBytes != null);

      if (imageBytes == null) {
        // Tanpa gambar → kirim JSON biasa
        return await http.post(
          uri,
          headers: headers,
          body: jsonEncode(data),
        );
      }

      // Dengan gambar → MultipartRequest
      var request = http.MultipartRequest('POST', uri);
      request.headers.addAll(headers);
      request.fields.addAll(data.map((key, value) => MapEntry(key, value.toString())));

      request.files.add(
        http.MultipartFile.fromBytes(
          'image', // nama field sesuai di Laravel (misal: $request->file('image'))
          imageBytes,
          filename: imageName ?? 'product_image.jpg',
        ),
      );

      final streamedResponse = await request.send();
      return await http.Response.fromStream(streamedResponse);
    } catch (e) {
      return http.Response('Error: $e', 500);
    }
  }

  /// Update produk (dengan gambar opsional)
  Future<http.Response> updateProduct(
    String id,
    Map<String, dynamic> data, {
    Uint8List? imageBytes,
    String? imageName,
  }) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/products/$id');
      final headers = await _getHeaders(multipart: imageBytes != null);

      if (imageBytes == null) {
        // Tanpa gambar baru → kirim JSON biasa (PUT)
        return await http.put(
          uri,
          headers: headers,
          body: jsonEncode(data),
        );
      }

      // Dengan gambar baru → gunakan MultipartRequest + spoofing _method untuk Laravel
      var request = http.MultipartRequest('POST', uri);
      request.headers.addAll(headers);
      request.fields['_method'] = 'PUT'; // Laravel form method spoofing
      request.fields.addAll(data.map((key, value) => MapEntry(key, value.toString())));

      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: imageName ?? 'product_image.jpg',
        ),
      );

      final streamedResponse = await request.send();
      return await http.Response.fromStream(streamedResponse);
    } catch (e) {
      return http.Response('Error: $e', 500);
    }
  }

  /// Hapus produk
  Future<http.Response> deleteProduct(String id) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/products/$id');
      final headers = await _getHeaders();

      return await http.delete(uri, headers: headers);
    } catch (e) {
      return http.Response('Error: $e', 500);
    }
  }
}