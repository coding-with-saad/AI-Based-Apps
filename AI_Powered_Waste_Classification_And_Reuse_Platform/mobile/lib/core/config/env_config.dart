import 'package:flutter/foundation.dart';

import '../storage/secure_storage.dart';

enum Environment { dev, staging, prod }

class EnvConfig {
  static Environment environment = Environment.dev;
  static String _overrideBaseUrl = '';
  static bool isEmulator = false; // Set to true if testing on Android emulator

  static Future<void> loadCustomBaseUrl() async {
    final savedUrl = await SecureStorage.getCustomBaseUrl();
    if (savedUrl != null && savedUrl.isNotEmpty) {
      _overrideBaseUrl = savedUrl;
    }
  }

  static Future<void> setCustomBaseUrl(String url) async {
    _overrideBaseUrl = url.trim();
    await SecureStorage.saveCustomBaseUrl(_overrideBaseUrl);
  }

  /// Resolves target base URL:
  /// 1. Custom Overridden Base URL
  /// 2. Physical Android Device with ADB Reverse (http://127.0.0.1:5000/api/v1)
  /// 3. Android Emulator (http://10.0.2.2:5000/api/v1)
  /// 4. Web / Windows Desktop (http://localhost:5000/api/v1)
  static String get baseUrl {
    if (_overrideBaseUrl.isNotEmpty) {
      return _overrideBaseUrl.endsWith('/api/v1')
          ? _overrideBaseUrl
          : 'http://$_overrideBaseUrl:5000/api/v1';
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return isEmulator
          ? 'http://10.0.2.2:5000/api/v1'
          : 'http://127.0.0.1:5000/api/v1';
    }

    return 'http://localhost:5000/api/v1';
  }

  static const Duration requestTimeout = Duration(seconds: 10);
  static const int maxRetries = 2;
}
