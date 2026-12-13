import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_app_bar.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_chip.dart';
import 'idea_details_screen.dart';

class ReuseIdeasScreen extends StatefulWidget {
  final String? initialCategory;

  const ReuseIdeasScreen({super.key, this.initialCategory});

  @override
  State<ReuseIdeasScreen> createState() => _ReuseIdeasScreenState();
}

class _ReuseIdeasScreenState extends State<ReuseIdeasScreen> {
  String? _selectedCategory;

  final List<Map<String, dynamic>> _mockIdeas = [
    {
      'id': 'idea_plastic_1',
      'category': 'Plastic',
      'title': 'Self-Watering Bottle Planter',
      'explanation': 'Transform empty plastic beverage bottles into self-watering planters.',
      'difficulty': 'Easy',
      'time_band': '20-30 mins',
      'cost_band': 'Free',
      'is_hazardous': false,
    },
    {
      'id': 'idea_cardboard_1',
      'category': 'Cardboard',
      'title': 'Desktop Desk Organizer',
      'explanation':
          'Turn shipping boxes into compartmentalized desktop organizers.',
      'difficulty': 'Easy',
      'time_band': '30-45 mins',
      'cost_band': 'Free',
      'is_hazardous': false,
    },
    {
      'id': 'idea_batteries_1',
      'category': 'Batteries',
      'title': 'Hazardous Safe Disposal Notice',
      'explanation':
          'Batteries contain toxic chemicals. DIY upcycling is prohibited.',
      'difficulty': 'N/A',
      'time_band': 'N/A',
      'cost_band': 'N/A',
      'is_hazardous': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
  }

  @override
  Widget build(BuildContext context) {
    final filteredIdeas = _selectedCategory == null
        ? _mockIdeas
        : _mockIdeas
              .where(
                (i) =>
                    i['category'].toString().toLowerCase() ==
                    _selectedCategory!.toLowerCase(),
              )
              .toList();

    return Scaffold(
      appBar: const AppAppBar(title: 'Curated Reuse Ideas'),
      body: SafeArea(
        child: Column(
          children: [
            // Category Filter Chips
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    AppChip(
                      label: 'All',
                      isSelected: _selectedCategory == null,
                      onTap: () => setState(() => _selectedCategory = null),
                    ),
                    const SizedBox(width: 8),
                    AppChip(
                      label: 'Plastic',
                      isSelected: _selectedCategory == 'Plastic',
                      onTap: () =>
                          setState(() => _selectedCategory = 'Plastic'),
                    ),
                    const SizedBox(width: 8),
                    AppChip(
                      label: 'Cardboard',
                      isSelected: _selectedCategory == 'Cardboard',
                      onTap: () =>
                          setState(() => _selectedCategory = 'Cardboard'),
                    ),
                    const SizedBox(width: 8),
                    AppChip(
                      label: 'Batteries',
                      isSelected: _selectedCategory == 'Batteries',
                      onTap: () =>
                          setState(() => _selectedCategory = 'Batteries'),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                itemCount: filteredIdeas.length,
                itemBuilder: (context, index) {
                  final idea = filteredIdeas[index];
                  final isHazardous = idea['is_hazardous'] == true;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: AppCard(
                      backgroundColor: isHazardous
                          ? const Color(0xFFFFEBEE)
                          : AppColors.cardSurface,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                IdeaDetailsScreen(ideaId: idea['id']),
                          ),
                        );
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Chip(
                                label: Text(idea['category']),
                                backgroundColor: isHazardous
                                    ? AppColors.errorRed
                                    : AppColors.lightMint,
                                labelStyle: TextStyle(
                                  color: isHazardous
                                      ? Colors.white
                                      : AppColors.forestGreen,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                idea['difficulty'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            idea['title'],
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            idea['explanation'],
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
