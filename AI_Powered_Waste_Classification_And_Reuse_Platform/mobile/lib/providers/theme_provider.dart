import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeData get themeData => AppTheme.lightTheme;
}
