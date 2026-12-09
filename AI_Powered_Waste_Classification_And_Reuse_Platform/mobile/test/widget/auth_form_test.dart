import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:greenguardian_mobile/features/auth/login_screen.dart';
import 'package:greenguardian_mobile/providers/auth_provider.dart';

void main() {
  testWidgets('Login screen validation test for empty fields',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
        ],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    // Verify Sign In button exists
    expect(find.text('Sign In'), findsOneWidget);

    // Tap Sign In with empty fields
    await tester.tap(find.text('Sign In'));
    await tester.pump();

    // Verify validation errors appear
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });
}
