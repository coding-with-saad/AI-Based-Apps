import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_app_bar.dart';
import '../../core/widgets/app_card.dart';

class EcoShoppingScreen extends StatelessWidget {
  const EcoShoppingScreen({super.key});

  final List<Map<String, String>> _items = const [
    {
      'title': 'Stainless Steel Water Bottle',
      'category': 'Plastic Alternative',
      'benefits':
          'Replaces single-use plastic bottles, durable for years, BPA-free.',
      'limitations':
          'Requires energy-intensive initial manufacturing; heavier than plastic.',
      'maintenance':
          'High durability (5+ years). Wash daily with warm soapy water.',
      'end_of_life':
          '100% recyclable at end of lifecycle via metal recycling scrap facilities.',
    },
    {
      'title': 'Bamboo Toothbrush',
      'category': 'Hygiene',
      'benefits': 'Biodegradable handle harvested from fast-growing bamboo.',
      'limitations':
          'Bristles (nylon) must be removed before composting handle.',
      'maintenance':
          'Replaced every 3 months. Store in dry area to prevent mold.',
      'end_of_life':
          'Handle is industrial/home compostable; remove nylon bristles for plastic waste.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Educational Eco Shopping Assistant'),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: _items.length,
          itemBuilder: (context, index) {
            final item = _items[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['title']!,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Chip(
                      label: Text(item['category']!),
                      backgroundColor: AppColors.lightMint,
                      labelStyle: const TextStyle(
                        color: AppColors.forestGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildSection('Benefits', item['benefits']!),
                    _buildSection('Limitations', item['limitations']!),
                    _buildSection(
                      'Durability & Maintenance',
                      item['maintenance']!,
                    ),
                    _buildSection('End-of-Life', item['end_of_life']!),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSection(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.emeraldGreen,
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
