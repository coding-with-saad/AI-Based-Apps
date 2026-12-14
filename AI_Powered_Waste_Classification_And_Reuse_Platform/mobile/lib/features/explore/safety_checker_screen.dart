import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_app_bar.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_loading_indicator.dart';

class SafetyCheckerScreen extends StatefulWidget {
  const SafetyCheckerScreen({super.key});

  @override
  State<SafetyCheckerScreen> createState() => _SafetyCheckerScreenState();
}

class _SafetyCheckerScreenState extends State<SafetyCheckerScreen> {
  final ApiClient _apiClient = ApiClient();

  bool _isLoading = true;
  List<Map<String, dynamic>> _guidelines = [];

  final List<Map<String, dynamic>> _fallbackGuidelines = const [
    {
      'category': 'Batteries',
      'hazard_level': 'High',
      'primary_risk':
          'Chemical leak, toxic heavy metal exposure, or thermal fire hazard.',
      'prohibited_actions':
          'Never cut, crush, burn, or attempt DIY upcycling with batteries.',
      'handling_instructions': 'Store in a dry, non-conductive container. Cover terminals with electrical tape.',
      'disposal_guidance': 'Deliver to municipal hazardous waste collection or battery recycling drop-off bins.',
    },
    {
      'category': 'Broken Glass',
      'hazard_level': 'Medium-High',
      'primary_risk': 'Puncture wounds and severe cut lacerations.',
      'prohibited_actions':
          'Never place loose broken glass directly into plastic trash bags.',
      'handling_instructions': 'Wear thick cut-resistant gloves and safety goggles. Sweep small pieces into cardboard.',
      'disposal_guidance': 'Wrap securely in rigid cardboard box, seal with tape, label BROKEN GLASS, and dispose per municipal guidelines.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _fetchSafetyGuidelines();
  }

  Future<void> _fetchSafetyGuidelines() async {
    setState(() => _isLoading = true);

    try {
      final response = await _apiClient.get(
        '/safety/guidelines',
        requiresAuth: false,
      );
      final data = response['data'];

      List<Map<String, dynamic>> loadedData = [];
      if (data is List) {
        loadedData = data
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }

      setState(() {
        _guidelines = loadedData.isNotEmpty ? loadedData : _fallbackGuidelines;
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _guidelines = _fallbackGuidelines;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Hazardous Waste Safety Guide'),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: AppLoadingIndicator(
                  message: 'Loading safety guidelines...',
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: _guidelines.length,
                itemBuilder: (context, index) {
                  final guide = _guidelines[index];
                  final category = guide['category']?.toString() ?? 'Waste';
                  final risk =
                      guide['primary_risk']?.toString() ??
                      guide['risk']?.toString() ??
                      '';
                  final prohibited =
                      guide['prohibited_actions']?.toString() ??
                      guide['prohibited']?.toString() ??
                      '';
                  final handling =
                      guide['handling_instructions']?.toString() ??
                      guide['handling']?.toString() ??
                      '';
                  final disposal =
                      guide['disposal_guidance']?.toString() ??
                      guide['disposal']?.toString() ??
                      '';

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
                                category,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.errorRed,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _buildDangerSection('Prohibited Action', prohibited),
                          _buildDangerSection('Risk', risk),
                          _buildDangerSection('Safe Handling', handling),
                          _buildDangerSection('Official Disposal', disposal),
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
    if (desc.isEmpty) return const SizedBox.shrink();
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
