import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_app_bar.dart';
import '../../core/widgets/app_card.dart';

class SafetyCheckerScreen extends StatelessWidget {
  const SafetyCheckerScreen({super.key});

  final List<Map<String, String>> _guidelines = const [
    {
      'category': 'Batteries',
      'hazard_level': 'High',
      'risk':
          'Chemical leak, toxic heavy metal exposure, or thermal fire hazard.',
      'prohibited':
          'Never cut, crush, burn, or attempt DIY upcycling with batteries.',
      'handling':
          'Store in a dry, non-conductive container. Cover terminals with electrical tape.',
      'disposal':
          'Deliver to municipal hazardous waste collection or battery recycling drop-off bins.',
    },
    {
      'category': 'Broken Glass',
      'hazard_level': 'Medium-High',
      'risk': 'Puncture wounds and severe cut lacerations.',
      'prohibited':
          'Never place loose broken glass directly into plastic trash bags.',
      'handling':
          'Wear thick cut-resistant gloves and safety goggles. Sweep small pieces into cardboard.',
      'disposal':
          'Wrap securely in rigid cardboard box, seal with tape, label BROKEN GLASS, and dispose per municipal guidelines.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Hazardous Waste Safety Guide'),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: _guidelines.length,
          itemBuilder: (context, index) {
            final guide = _guidelines[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: AppCard(
                backgroundColor: const Color(0xFFFFEBEE),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: AppColors.errorRed,
                          size: 28,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          guide['category']!,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.errorRed,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildDangerSection(
                      'Prohibited Action',
                      guide['prohibited']!,
                    ),
                    _buildDangerSection('Risk', guide['risk']!),
                    _buildDangerSection('Safe Handling', guide['handling']!),
                    _buildDangerSection(
                      'Official Disposal',
                      guide['disposal']!,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDangerSection(String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            desc,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
