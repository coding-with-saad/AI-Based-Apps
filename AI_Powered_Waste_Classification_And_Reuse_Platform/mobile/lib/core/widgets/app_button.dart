import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radii.dart';

enum AppButtonVariant { primary, secondary, outlined, text }

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool isDisabled;
  final bool isFullWidth;
  final IconData? icon;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.isDisabled = false,
    this.isFullWidth = true,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = (isLoading || isDisabled) ? null : onPressed;
    final minSize = Size(isFullWidth ? double.infinity : 0, 50);

    if (variant == AppButtonVariant.outlined) {
      return OutlinedButton(
        onPressed: effectiveOnPressed,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.forestGreen, width: 1.5),
          minimumSize: minSize,
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.borderMd),
        ),
        child: _buildChild(AppColors.forestGreen),
      );
    }

    if (variant == AppButtonVariant.secondary) {
      return ElevatedButton(
        onPressed: effectiveOnPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.lightMint,
          foregroundColor: AppColors.forestGreen,
          elevation: 0,
          minimumSize: minSize,
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.borderMd),
        ),
        child: _buildChild(AppColors.forestGreen),
      );
    }

    if (variant == AppButtonVariant.text) {
      return TextButton(
        onPressed: effectiveOnPressed,
        child: _buildChild(AppColors.forestGreen),
      );
    }

    // Default Primary
    return ElevatedButton(
      onPressed: effectiveOnPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.forestGreen,
        foregroundColor: Colors.white,
        elevation: 2,
        minimumSize: minSize,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.borderMd),
      ),
      child: _buildChild(Colors.white),
    );
  }

  Widget _buildChild(Color color) {
    if (isLoading) {
      return SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      );
    }

    if (icon != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    return Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
      overflow: TextOverflow.ellipsis,
    );
  }
}
