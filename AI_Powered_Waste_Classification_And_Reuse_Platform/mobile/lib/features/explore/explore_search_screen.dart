import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_error.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_app_bar.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_loading_indicator.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/app_text_field.dart';

class ExploreSearchScreen extends StatefulWidget {
  const ExploreSearchScreen({super.key});

  @override
  State<ExploreSearchScreen> createState() => _ExploreSearchScreenState();
}

class _ExploreSearchScreenState extends State<ExploreSearchScreen> {
  final ApiClient _apiClient = ApiClient();
  final TextEditingController _searchController = TextEditingController();

  bool _isSearching = false;
  String? _errorMessage;
  Map<String, dynamic>? _searchResponse;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      AppSnackbar.showError(context, 'Please enter a search query.');
      return;
    }

    setState(() {
      _isSearching = true;
      _errorMessage = null;
      _searchResponse = null;
    });

    try {
      final response = await _apiClient.get(
        '/external/search?q=${Uri.encodeComponent(query)}',
        requiresAuth: true,
      );
      final data = response['data'] as Map<String, dynamic>?;

      if (!mounted) return;
      setState(() {
        _searchResponse = data;
        _isSearching = false;
      });
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Tavily Search service temporarily unavailable (Status ${e.statusCode}). Please verify your TAVILY_API_KEY in backend/.env or try again.';
        _isSearching = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isSearching = false;
      });
    }
  }

  void _showUrlDetails(String title, String url) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, style: const TextStyle(fontSize: 16)),
        content: SelectableText(
          'Source URL:\n$url',
          style: const TextStyle(color: AppColors.forestGreen),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isConfigured = _searchResponse?['is_configured'] ?? true;
    final setupGuidance = _searchResponse?['setup_guidance']?.toString();
    final results = (_searchResponse?['results'] as List?)
            ?.map((item) => Map<String, dynamic>.from(item))
            .toList() ??
        [];

    return Scaffold(
      appBar: const AppAppBar(title: 'AI Web Search (Tavily)'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Search recycling & upcycling topics',
                      hint: 'e.g. plastic bottle crafts',
                      controller: _searchController,
                      onChanged: (_) {},
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: 24.0),
                    child: AppButton(
                      text: 'Search',
                      icon: Icons.search_rounded,
                      isFullWidth: false,
                      onPressed: _isSearching ? null : _performSearch,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_isAnalyzingLoadingOrSearching)
                const Expanded(
                  child: Center(
                    child: AppLoadingIndicator(
                      message: 'Searching via Tavily API...',
                    ),
                  ),
                )
              else if (_errorMessage != null)
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: AppCard(
                        backgroundColor: const Color(0xFFFFEBEE),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.warning_amber_rounded,
                                size: 40,
                                color: AppColors.errorRed,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Search Error',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: AppColors.errorRed,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _errorMessage!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              else if (!isConfigured && setupGuidance != null)
                Expanded(
                  child: Center(
                    child: AppCard(
                      backgroundColor: const Color(0xFFFFEBEE),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.vpn_key_off_rounded,
                              size: 40,
                              color: AppColors.errorRed,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Tavily API Key Unconfigured',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: AppColors.errorRed,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              setupGuidance,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              else if (_searchResponse != null && results.isEmpty)
                const Expanded(
                  child: Center(
                    child: Text(
                      'No web search results found. Try another query.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              else if (results.isNotEmpty)
                Expanded(
                  child: ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final item = results[index];
                      final title = item['title']?.toString() ?? 'Result';
                      final snippet = item['snippet']?.toString() ?? '';
                      final url = item['url']?.toString() ?? '';

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: AppCard(
                          onTap: () => _showUrlDetails(title, url),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.forestGreen,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                snippet,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                url,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.emeraldGreen,
                                  decoration: TextDecoration.underline,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                )
              else
                const Expanded(
                  child: Center(
                    child: Text(
                      'Enter a query above to search recycling and upcycling guides.',
                      style: TextStyle(color: AppColors.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  bool get _isAnalyzingLoadingOrSearching => _isAnalyzingState();
  bool _isAnalyzingState() => _isSearching;
}
