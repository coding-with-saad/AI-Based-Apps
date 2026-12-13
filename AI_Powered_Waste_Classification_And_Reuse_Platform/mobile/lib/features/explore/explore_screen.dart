import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_app_bar.dart';
import '../../core/widgets/app_card.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(
        title: 'Explore & Discover',
        showBackButton: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            const Text(
              'Upcycling Hub',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.forestGreen,
              ),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [
                _buildExploreCard(
                  context,
                  'Reuse Ideas',
                  Icons.lightbulb,
                  AppColors.emeraldGreen,
                ),
                _buildExploreCard(
                  context,
                  'Safety Checker',
                  Icons.security,
                  AppColors.warningAmber,
                ),
                _buildExploreCard(
                  context,
                  'Eco Shopping',
                  Icons.shopping_bag,
                  AppColors.infoBlue,
                ),
                _buildExploreCard(
                  context,
                  'Community Feed',
                  Icons.people,
                  AppColors.successGreen,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExploreCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
  ) {
    return AppCard(
      onTap: () {},
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 36, color: color),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
