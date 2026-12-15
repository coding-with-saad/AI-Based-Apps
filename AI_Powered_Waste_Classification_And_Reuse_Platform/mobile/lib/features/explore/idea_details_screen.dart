import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_app_bar.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import 'diy_guide_screen.dart';
import 'youtube_search_screen.dart';

class IdeaDetailsScreen extends StatelessWidget {
  final String ideaId;

  const IdeaDetailsScreen({super.key, required this.ideaId});

  @override
  Widget build(BuildContext context) {
    final isHazardous = ideaId.contains('batteries');

    return Scaffold(
      appBar: const AppAppBar(title: 'Project Details'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isHazardous) ...[
                const AppCard(
                  backgroundColor: Color(0xFFFFEBEE),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: AppColors.errorRed,
                        size: 36,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Hazardous Material Safety Notice: DIY upcycling is prohibited for batteries, chemicals, and e-waste.',
                          style: TextStyle(
                            color: AppColors.errorRed,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
              Text(
                isHazardous
                    ? 'Hazardous Safe Disposal Notice'
                    : 'Self-Watering Bottle Planter',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Transparent Reuse Match Score: 92% (Compatible material, beginner friendly, free cost band). Note: Match score is distinct from CNN confidence.',
                style: TextStyle(
                  color: AppColors.emeraldGreen,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Required Materials:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                '• 1 Plastic Bottle\n• Cotton String\n• Potting Soil\n• Scissors',
              ),
              const SizedBox(height: 24),
              if (!isHazardous) ...[
                AppButton(
                  text: 'Start Step-by-Step DIY Guide',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DiyGuideScreen()),
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],
              AppButton(
                text: 'Search YouTube DIY Video Tutorials',
                icon: Icons.video_library_rounded,
                variant: AppButtonVariant.outlined,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const YoutubeSearchScreen(
                        initialQuery: 'bottle upcycling DIY tutorial',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
