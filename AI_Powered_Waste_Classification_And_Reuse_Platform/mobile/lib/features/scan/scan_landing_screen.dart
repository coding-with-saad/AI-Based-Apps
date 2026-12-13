import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_app_bar.dart';
import '../../core/widgets/app_button.dart';
import 'image_preview_screen.dart';

class ScanLandingScreen extends StatelessWidget {
  const ScanLandingScreen({super.key});

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source, imageQuality: 85);

    if (pickedFile != null && context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ImagePreviewScreen(imagePath: pickedFile.path),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'AI Waste Scanner', showBackButton: false),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.center_focus_strong_rounded,
                size: 96,
                color: AppColors.forestGreen,
              ),
              const SizedBox(height: 24),
              Text(
                'Scan Your Waste',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 12),
              const Text(
                'Take a clear photo of paper, plastic, metal, glass, or organic waste to get instant AI classification and upcycling guidance.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, height: 1.5),
              ),
              const SizedBox(height: 48),
              AppButton(
                text: 'Capture Photo',
                icon: Icons.camera_alt_rounded,
                onPressed: () => _pickImage(context, ImageSource.camera),
              ),
              const SizedBox(height: 16),
              AppButton(
                text: 'Upload from Gallery',
                icon: Icons.photo_library_rounded,
                variant: AppButtonVariant.outlined,
                onPressed: () => _pickImage(context, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
