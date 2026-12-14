import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_app_bar.dart';
import 'core/widgets/app_button.dart';
import 'core/widgets/app_card.dart';
import 'features/auth/login_screen.dart';
import 'features/shell/main_shell.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GreenGuardianApp());
}

class GreenGuardianApp extends StatelessWidget {
  const GreenGuardianApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'GreenGuardian AI',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            home: const SplashLandingScreen(),
          );
        },
      ),
    );
  }
}

class SplashLandingScreen extends StatefulWidget {
  const SplashLandingScreen({super.key});

  @override
  State<SplashLandingScreen> createState() => _SplashLandingScreenState();
}

class _SplashLandingScreenState extends State<SplashLandingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final authProvider = context.read<AuthProvider>();
      await authProvider.tryAutoLogin();
      if (!mounted) return;
      if (authProvider.isAuthenticated) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainShell()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: const AppAppBar(title: 'GreenGuardian AI', showBackButton: false),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.eco_rounded,
                size: 80,
                color: AppColors.forestGreen,
              ),
              const SizedBox(height: 16),
              Text(
                'GreenGuardian AI',
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .displayMedium
                    ?.copyWith(color: AppColors.forestGreen),
              ),
              const SizedBox(height: 8),
              Text(
                'AI-Powered Waste Classification & Upcycling Platform',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 48),
              if (authProvider.isLoading)
                const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.forestGreen,
                  ),
                )
              else
                AppCard(
                  child: Column(
                    children: [
                      const Text(
                        'Join GreenGuardian AI',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Classify waste using on-device AI, discover DIY reuse ideas, and track your environmental impact.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 20),
                      AppButton(
                        text: 'Get Started / Login',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
