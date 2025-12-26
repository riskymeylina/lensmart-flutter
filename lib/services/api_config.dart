// lib/config/api_config.dart
import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _port = '8000';

  static const String _productionDomain = 'https://yourproductiondomain.com';

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:$_port/api';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:$_port/api';
    }

    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return 'http://localhost:$_port/api';
    }

    return 'http://192.168.1.105:$_port/api'; // Ganti dengan IP lokal PC kamu untuk HP fisik

    // return '$_productionDomain/api';
  }

  static String imageUrl(String path) {
    if (path.isEmpty) {
      return 'https://via.placeholder.com/300x300.png?text=No+Image';
    }

    if (path.startsWith('http')) {
      return path;
    }

    String rootUrl = baseUrl.replaceAll('/api', '');
    return '$rootUrl/storage/$path';
  }
}