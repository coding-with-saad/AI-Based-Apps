import 'package:flutter_test/flutter_test.dart';
import 'package:greenguardian_mobile/core/theme/app_colors.dart';
import 'package:greenguardian_mobile/core/theme/app_theme.dart';
import 'package:greenguardian_mobile/core/network/api_error.dart';

void main() {
  group('Design System & Network Unit Tests', () {
    test('AppColors brand token verification', () {
      expect(AppColors.forestGreen.toARGB32(), 0xFF1B4D3E);
      expect(AppColors.emeraldGreen.toARGB32(), 0xFF2E7D32);
      expect(AppColors.backgroundOffWhite.toARGB32(), 0xFFF8F9FA);
    });

    test('AppTheme Material 3 light theme configuration', () {
      final theme = AppTheme.lightTheme;
      expect(theme.useMaterial3, true);
      expect(theme.colorScheme.primary, AppColors.forestGreen);
      expect(theme.colorScheme.surface, AppColors.cardSurface);
    });

    test('ApiError envelope parsing', () {
      final json = {
        'success': false,
        'error': {
          'code': 'UNAUTHORIZED',
          'message': 'Invalid authentication token',
        },
      };
      final error = ApiError.fromJson(json, 401);
      expect(error.code, 'UNAUTHORIZED');
      expect(error.message, 'Invalid authentication token');
      expect(error.statusCode, 401);
    });
  });
}
