import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_app_bar.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_snackbar.dart';

class DiyGuideScreen extends StatefulWidget {
  const DiyGuideScreen({super.key});

  @override
  State<DiyGuideScreen> createState() => _DiyGuideScreenState();
}

class _DiyGuideScreenState extends State<DiyGuideScreen> {
  int _currentStep = 0;

  final List<String> _steps = [
    'Cut the plastic bottle in half horizontally using clean scissors.',
    'Thread cotton string through the bottle cap hole so it hangs down into the lower reservoir.',
    'Invert the top half into the bottom base and fill with potting soil and seeds.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'DIY Step-by-Step Guide'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(
                value: (_currentStep + 1) / _steps.length,
                color: AppColors.forestGreen,
                backgroundColor: AppColors.lightMint,
              ),
              const SizedBox(height: 24),
              Text(
                'Step ${_currentStep + 1} of ${_steps.length}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.emeraldGreen,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: AppCard(
                  child: Center(
                    child: Text(
                      _steps[_currentStep],
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  if (_currentStep > 0)
                    Expanded(
                      child: AppButton(
                        text: 'Previous',
                        variant: AppButtonVariant.outlined,
                        onPressed: () {
                          setState(() => _currentStep--);
                        },
                      ),
                    ),
                  if (_currentStep > 0) const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      text: _currentStep < _steps.length - 1
                          ? 'Next Step'
                          : 'Mark as Completed',
                      onPressed: () {
                        if (_currentStep < _steps.length - 1) {
                          setState(() => _currentStep++);
                        } else {
                          AppSnackbar.showSuccess(
                            context,
                            'Project marked as completed! Eco points added.',
                          );
                          Navigator.pop(context);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
