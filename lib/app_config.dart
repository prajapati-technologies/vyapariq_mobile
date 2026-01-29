import 'package:flutter/foundation.dart';

class AppConfig {
  /// Update this to your Laravel base URL.
  ///
  /// Examples:
  /// - Android emulator -> http://10.0.2.2/EkBill/backend/public
  /// - Real device (same WiFi) -> http://192.168.1.50/EkBill/backend/public
  /// - Local PC -> http://localhost/EkBill/backend/public
  static String get backendBaseUrl {
    if (kIsWeb) {
      return 'http://localhost/EkBill/backend/public';
    }
    return 'http://10.0.2.2/EkBill/backend/public';
  }

  static Uri apiUri(String path) {
    final normalized = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$backendBaseUrl$normalized');
  }
}
