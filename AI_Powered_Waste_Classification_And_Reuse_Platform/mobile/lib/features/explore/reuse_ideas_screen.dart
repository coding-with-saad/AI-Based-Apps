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

  final List<String> _allCategories = const [
    'Plastic',
    'Glass',
    'Cardboard',
    'Metal',
    'Clothes',
    'Shoes',
    'Paper',
    'Organic',
    'Mixed Trash',
    'Batteries',
  ];

  final List<Map<String, dynamic>> _mockIdeas = [
    {
      'id': 'idea_plastic_1',
      'category': 'Plastic',
      'title': 'Self-Watering Bottle Planter',
      'explanation':
          'Transform empty plastic beverage bottles into self-watering planters for herbs and seedlings.',
      'difficulty': 'Easy',
      'time_band': '20-30 mins',
      'cost_band': 'Free',
      'is_hazardous': false,
    },
    {
      'id': 'idea_glass_1',
      'category': 'Glass',
      'title': 'Decorative Glass Jar Lantern',
      'explanation':
          'Turn glass jars into beautiful candle lanterns or desk organizers with twine and paint.',
      'difficulty': 'Easy',
      'time_band': '15-20 mins',
      'cost_band': 'Low',
      'is_hazardous': false,
    },
    {
      'id': 'idea_cardboard_1',
      'category': 'Cardboard',
      'title': 'Desktop Desk Organizer',
      'explanation':
          'Turn shipping boxes into compartmentalized desktop stationery and notebook organizers.',
      'difficulty': 'Easy',
      'time_band': '30-45 mins',
      'cost_band': 'Free',
      'is_hazardous': false,
    },
    {
      'id': 'idea_metal_1',
      'category': 'Metal',
      'title': 'Tin Can Herb Garden Pots',
      'explanation':
          'Clean and paint tin soup cans to create charming rustic planters for kitchen herbs.',
      'difficulty': 'Easy',
      'time_band': '20-25 mins',
      'cost_band': 'Free',
      'is_hazardous': false,
    },
    {
      'id': 'idea_clothes_1',
      'category': 'Clothes',
      'title': 'T-Shirt Grocery Tote Bag',
      'explanation':
          'Repurpose old cotton t-shirts into durable, washable grocery and shopping bags without sewing.',
      'difficulty': 'Medium',
      'time_band': '30-40 mins',
      'cost_band': 'Free',
      'is_hazardous': false,
    },
    {
      'id': 'idea_shoes_1',
      'category': 'Shoes',
      'title': 'Hanging Shoe Pocket Wall Organizer',
      'explanation':
          'Mount worn canvas shoes on a wooden board to create a unique entryway wall organizer.',
      'difficulty': 'Medium',
      'time_band': '40-50 mins',
      'cost_band': 'Low',
      'is_hazardous': false,
    },
    {
      'id': 'idea_paper_1',
      'category': 'Paper',
      'title': 'Handmade Seed Paper Notebook',
      'explanation':
          'Blend shredded waste paper with wildflowers to create plantable handmade stationary.',
      'difficulty': 'Medium',
      'time_band': '45-60 mins',
      'cost_band': 'Free',
      'is_hazardous': false,
    },
    {
      'id': 'idea_organic_1',
      'category': 'Organic',
      'title': 'Kitchen Scrap Composting Bin',
      'explanation':
          'Turn fruit and vegetable food scraps into nutrient-rich organic compost for gardening.',
      'difficulty': 'Easy',
      'time_band': '10-15 mins',
      'cost_band': 'Free',
      'is_hazardous': false,
    },
    {
      'id': 'idea_trash_1',
      'category': 'Mixed Trash',
      'title': 'Eco-Brick Plastic Insulation',
      'explanation':
          'Pack clean non-recyclable soft plastics tightly into bottles to create sturdy eco-bricks.',
      'difficulty': 'Hard',
      'time_band': '1-2 hours',
      'cost_band': 'Free',
      'is_hazardous': false,
    },
    {
      'id': 'idea_batteries_1',
      'category': 'Batteries',
      'title': 'Hazardous Safe Disposal Notice',
      'explanation':
          'Batteries contain toxic heavy metals and toxic chemicals. DIY upcycling is strictly prohibited.',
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
            // Informative Header Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16.0),
              color: AppColors.lightMint.withOpacity(0.4),
              child: const Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    color: AppColors.forestGreen,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Browse sustainable DIY upcycling crafts and safe disposal instructions for all 10 waste categories.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.forestGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Category Filter Chips
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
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
                    ..._allCategories.map((cat) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: AppChip(
                          label: cat,
                          isSelected: _selectedCategory?.toLowerCase() ==
                              cat.toLowerCase(),
                          onTap: () => setState(() => _selectedCategory = cat),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            Expanded(
              child: filteredIdeas.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.inbox_rounded,
                              size: 48,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No upcycling ideas found for "$_selectedCategory".',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: () =>
                                  setState(() => _selectedCategory = null),
                              child: const Text('Show All Categories'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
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
