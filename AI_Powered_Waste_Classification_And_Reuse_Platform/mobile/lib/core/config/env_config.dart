import 'package:flutter/foundation.dart';

enum Environment { dev, staging, prod }

class EnvConfig {
  static Environment environment = Environment.dev;

  // Configurable host IP for physical device testing on local Wi-Fi LAN
  static String customLanIp = '';

  /// Resolves appropriate base URL depending on target device/platform.
  /// - Android Emulator: 10.0.2.2:5000
  /// - Physical Phone on LAN: customLanIp:5000
  /// - Web / Windows Desktop / iOS Simulator: localhost:5000
  static String get baseUrl {
    if (customLanIp.isNotEmpty) {
      return 'http://$customLanIp:5000/api/v1';
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000/api/v1';
    }

    return 'http://localhost:5000/api/v1';
  }

  static const Duration requestTimeout = Duration(seconds: 15);
}
