import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_app_bar.dart';
import '../../core/widgets/app_card.dart';
import '../community/community_feed_screen.dart';
import 'eco_shopping_screen.dart';
import 'explore_search_screen.dart';
import 'reuse_ideas_screen.dart';
import 'safety_checker_screen.dart';
import 'youtube_search_screen.dart';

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
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ReuseIdeasScreen(),
                      ),
                    );
                  },
                ),
                _buildExploreCard(
                  context,
                  'AI Web Search',
                  Icons.travel_explore_rounded,
                  Colors.indigo,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ExploreSearchScreen(),
                      ),
                    );
                  },
                ),
                _buildExploreCard(
                  context,
                  'YouTube DIY Guides',
                  Icons.video_library_rounded,
                  Colors.red.shade700,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const YoutubeSearchScreen(),
                      ),
                    );
                  },
                ),
                _buildExploreCard(
                  context,
                  'Safety Checker',
                  Icons.security,
                  AppColors.warningAmber,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SafetyCheckerScreen(),
                      ),
                    );
                  },
                ),
                _buildExploreCard(
                  context,
                  'Eco Shopping',
                  Icons.shopping_bag,
                  AppColors.infoBlue,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const EcoShoppingScreen(),
                      ),
                    );
                  },
                ),
                _buildExploreCard(
                  context,
                  'Community Feed',
                  Icons.people,
                  AppColors.successGreen,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CommunityFeedScreen(),
                      ),
                    );
                  },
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
    Color color, {
    required VoidCallback onTap,
  }) {
    return AppCard(
      onTap: onTap,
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
