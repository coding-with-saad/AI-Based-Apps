import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_app_bar.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_loading_indicator.dart';

class EcoShoppingScreen extends StatefulWidget {
  const EcoShoppingScreen({super.key});

  @override
  State<EcoShoppingScreen> createState() => _EcoShoppingScreenState();
}

class _EcoShoppingScreenState extends State<EcoShoppingScreen> {
  final ApiClient _apiClient = ApiClient();

  bool _isLoading = true;
  List<Map<String, dynamic>> _items = [];

  final List<Map<String, dynamic>> _fallbackItems = const [
    {
      'title': 'Stainless Steel Water Bottle',
      'category': 'Plastic Alternative',
      'benefits':
          'Replaces single-use plastic bottles, durable for years, BPA-free.',
      'limitations':
          'Requires energy-intensive initial manufacturing; heavier than plastic.',
      'durability_maintenance':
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
      'durability_maintenance':
          'Replaced every 3 months. Store in dry area to prevent mold.',
      'end_of_life':
          'Handle is industrial/home compostable; remove nylon bristles for plastic waste.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _fetchEcoItems();
  }

  Future<void> _fetchEcoItems() async {
    setState(() => _isLoading = true);

    try {
      final response = await _apiClient.get(
        '/eco-shopping/items',
        requiresAuth: false,
      );
      final data = response['data'];

      List<Map<String, dynamic>> loadedData = [];
      if (data is List) {
        loadedData =
            data.map((item) => Map<String, dynamic>.from(item)).toList();
      }

      setState(() {
        _items = loadedData.isNotEmpty ? loadedData : _fallbackItems;
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _items = _fallbackItems;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Educational Eco Shopping Assistant'),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: AppLoadingIndicator(
                  message: 'Loading eco product alternatives...',
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: _items.length,
                itemBuilder: (context, index) {
                  final item = _items[index];
                  final title = item['title']?.toString() ?? 'Eco Product';
                  final category =
                      item['category']?.toString() ?? 'Sustainable';
                  final benefits = item['benefits']?.toString() ?? '';
                  final limitations = item['limitations']?.toString() ?? '';
                  final maintenance =
                      item['durability_maintenance']?.toString() ??
                          item['maintenance']?.toString() ??
                          '';
                  final endOfLife = item['end_of_life']?.toString() ?? '';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Chip(
                            label: Text(category),
                            backgroundColor: AppColors.lightMint,
                            labelStyle: const TextStyle(
                              color: AppColors.forestGreen,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildSection('Benefits', benefits),
                          _buildSection('Limitations', limitations),
                          _buildSection(
                            'Durability & Maintenance',
                            maintenance,
                          ),
                          _buildSection('End-of-Life', endOfLife),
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
    if (value.isEmpty) return const SizedBox.shrink();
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
