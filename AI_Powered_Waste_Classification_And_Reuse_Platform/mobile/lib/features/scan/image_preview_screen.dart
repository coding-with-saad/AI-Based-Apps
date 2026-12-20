import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../core/services/tflite_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_app_bar.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_loading_indicator.dart';
import '../explore/reuse_ideas_screen.dart';

class ImagePreviewScreen extends StatefulWidget {
  final String imagePath;

  const ImagePreviewScreen({super.key, required this.imagePath});

  @override
  State<ImagePreviewScreen> createState() => _ImagePreviewScreenState();
}

class _ImagePreviewScreenState extends State<ImagePreviewScreen> {
  final TfliteService _tfliteService = TfliteService();

  bool _isAnalyzing = false;
  PredictionResult? _result;
  String? _selectedLabel;
  int _selectedCandidateIndex = 0;
  String? _errorMessage;
  bool _showManualOverride = false;

  final List<String> _supportedCategories = const [
    'Batteries',
    'Cardboard',
    'Clothes',
    'Glass',
    'Metal',
    'Mixed Trash',
    'Organic',
    'Paper',
    'Plastic',
    'Shoes',
  ];

  @override
  void dispose() {
    _tfliteService.dispose();
    super.dispose();
  }

  Future<void> _analyzeImage() async {
    if (_isAnalyzing) return;

    setState(() {
      _isAnalyzing = true;
      _errorMessage = null;
    });

    try {
      final result = await _tfliteService.classifyImage(widget.imagePath);
      if (!mounted) return;
      setState(() {
        _result = result;
        // If uncertain (< 60%), require explicit user selection; otherwise default to model prediction
        _selectedLabel = result.isUncertain ? null : result.label;
        _selectedCandidateIndex = 0;
        _showManualOverride = false;
        _isAnalyzing = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isAnalyzing = false;
      });
    }
  }

  bool get _hasTop2Candidates {
    if (_result == null) return false;
    final conf = _result!.confidence;
    return conf >= 0.45 &&
        conf <= 0.65 &&
        _result!.top2Candidates.length >= 2 &&
        !_result!.isUncertain;
  }

  Future<void> _proceedToReuseIdeas() async {
    if (_result == null || _selectedLabel == null) return;

    final originalPrediction = _result!.top2Candidates.isNotEmpty
        ? _result!.top2Candidates[0].label
        : _result!.label;
    final selectedCategory = _selectedLabel!;
    final wasManuallyCorrected =
        _result!.isUncertain || _selectedCandidateIndex == 1 || (originalPrediction != selectedCategory);

    // Asynchronously submit scan record to backend API
    try {
      final apiClient = ApiClient();
      await apiClient.post(
        '/scans',
        body: {
          'category': selectedCategory,
          'confidence': _result!.confidence,
          'original_prediction': originalPrediction,
          'selected_category': selectedCategory,
          'was_manually_corrected': wasManuallyCorrected,
        },
        requiresAuth: true,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Offline mode: Scan details saved locally for navigation.',
            ),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReuseIdeasScreen(initialCategory: selectedCategory),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Analyze Waste'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image Preview Card
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 280,
                  width: double.infinity,
                  child: Image.file(
                    File(widget.imagePath),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey.shade200,
                      child: const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.broken_image_rounded,
                              size: 48,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 8),
                            Text('Unreadable image file'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Analysis Loading State
              if (_isAnalyzing) ...[
                const AppCard(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24.0),
                    child: Column(
                      children: [
                        AppLoadingIndicator(
                          message: 'Analyzing waste with CNN model...',
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Preprocessing 224x224 RGB image tensor',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Error Banner State
              if (_errorMessage != null && !_isAnalyzing) ...[
                AppCard(
                  backgroundColor: const Color(0xFFFFEBEE),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: AppColors.errorRed),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: AppColors.errorRed,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Classification Results View
              if (_result != null && !_isAnalyzing) ...[
                // Main Result Card
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                _result!.isUncertain
                                    ? Icons.warning_amber_rounded
                                    : Icons.check_circle_rounded,
                                color: _result!.isUncertain
                                    ? Colors.orange
                                    : AppColors.forestGreen,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'AI Classification',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _result!.isUncertain
                                  ? Colors.orange.withOpacity(0.15)
                                  : AppColors.lightMint,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${(_result!.confidence * 100).toStringAsFixed(1)}% Match',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: _result!.isUncertain
                                    ? Colors.deepOrange
                                    : AppColors.forestGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _selectedLabel ??
                            (_result!.isUncertain
                                ? 'Provisional / Needs Confirmation'
                                : _result!.label),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: _selectedLabel != null
                              ? AppColors.textPrimary
                              : Colors.orange.shade800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _result!.isUncertain
                            ? 'Low Model Confidence (${(_result!.confidence * 100).toStringAsFixed(1)}%). Please explicitly select the correct waste category below.'
                            : 'AI detected waste category. If incorrect, you can change it below.',
                        style: TextStyle(
                          fontSize: 13,
                          color: _result!.isUncertain
                              ? Colors.deepOrange
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Manual Override Toggle Button
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _showManualOverride = !_showManualOverride;
                            });
                          },
                          icon: Icon(
                            _showManualOverride
                                ? Icons.expand_less
                                : Icons.edit_outlined,
                            size: 16,
                            color: AppColors.forestGreen,
                          ),
                          label: Text(
                            _showManualOverride
                                ? 'Hide Category Override'
                                : 'Incorrect? Change Material Category',
                            style: const TextStyle(
                              color: AppColors.forestGreen,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Manual Override Dropdown Card (Always available or when toggled)
                if (_showManualOverride || _result!.isUncertain) ...[
                  AppCard(
                    backgroundColor: Colors.amber.shade50,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.edit_note_rounded,
                              size: 20,
                              color: Colors.amber.shade900,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _result!.isUncertain
                                  ? 'Provisional Classification Confirmation'
                                  : 'Manual Category Override',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.amber.shade900,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _result!.isUncertain
                              ? 'Please select the correct waste category from the 10 supported classes to proceed:'
                              : 'If the AI prediction is incorrect, select the correct waste category below:',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            color: Colors.amber.shade900,
                          ),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: _supportedCategories.contains(_selectedLabel)
                              ? _selectedLabel
                              : null,
                          decoration: InputDecoration(
                            hintText: '-- Select correct waste category --',
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          items: _supportedCategories
                              .map(
                                (cat) => DropdownMenuItem(
                                  value: cat,
                                  child: Text(cat,
                                      style: const TextStyle(fontSize: 13)),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _selectedLabel = val;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Top-2 Candidate Selection Card (Active when confidence 0.45 - 0.65)
                if (_hasTop2Candidates && !_result!.isUncertain) ...[
                  AppCard(
                    backgroundColor: AppColors.lightMint.withOpacity(0.5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.touch_app_rounded,
                              size: 20,
                              color: AppColors.forestGreen,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Suggested AI Candidate Categories',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: AppColors.forestGreen,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'The AI detected multiple candidate categories for this item. Tap to select your item:',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: List.generate(
                            _result!.top2Candidates.length,
                            (idx) {
                              final candidate = _result!.top2Candidates[idx];
                              final isSelected = _selectedCandidateIndex == idx;
                              final confPercent = (candidate.confidence * 100)
                                  .toStringAsFixed(1);

                              return AppChip(
                                label: '${candidate.label} ($confPercent%)',
                                isSelected: isSelected,
                                onTap: () {
                                  setState(() {
                                    _selectedLabel = candidate.label;
                                    _selectedCandidateIndex = idx;
                                  });
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // User Candidate Selection Distinguishing Banner
                  if (_selectedCandidateIndex == 1) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.blue.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: Colors.blue,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'User selected: $_selectedLabel (Original AI Top-1 Prediction: ${_result!.top2Candidates[0].label})',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ],

                // Navigation to Upcycling Ideas
                AppButton(
                  text: _selectedLabel != null
                      ? 'Explore Upcycling Ideas for $_selectedLabel'
                      : 'Please Confirm Waste Category Above',
                  icon: Icons.lightbulb_outline_rounded,
                  onPressed:
                      _selectedLabel != null ? _proceedToReuseIdeas : null,
                ),
                const SizedBox(height: 12),
              ],

              // Initial State: Analyze Button
              if (_result == null && !_isAnalyzing) ...[
                AppButton(
                  text: 'Analyze Waste with AI',
                  icon: Icons.bolt_rounded,
                  onPressed: _analyzeImage,
                ),
                const SizedBox(height: 12),
              ],

              // Retake Photo Button
              AppButton(
                text: 'Take / Pick Another Photo',
                variant: AppButtonVariant.outlined,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
