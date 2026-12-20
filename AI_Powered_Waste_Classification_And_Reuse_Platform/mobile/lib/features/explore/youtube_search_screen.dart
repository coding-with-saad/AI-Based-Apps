import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_app_bar.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_loading_indicator.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/app_text_field.dart';

class YoutubeSearchScreen extends StatefulWidget {
  final String? initialQuery;

  const YoutubeSearchScreen({super.key, this.initialQuery});

  @override
  State<YoutubeSearchScreen> createState() => _YoutubeSearchScreenState();
}

class _YoutubeSearchScreenState extends State<YoutubeSearchScreen> {
  final ApiClient _apiClient = ApiClient();
  late final TextEditingController _searchController;

  bool _isSearching = false;
  String? _errorMessage;
  Map<String, dynamic>? _searchResponse;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
        text: widget.initialQuery ?? 'upcycling DIY tutorial');
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _performSearch();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      AppSnackbar.showError(context, 'Please enter a video search query.');
      return;
    }

    setState(() {
      _isSearching = true;
      _errorMessage = null;
      _searchResponse = null;
    });

    try {
      final response = await _apiClient.get(
        '/external/youtube?q=${Uri.encodeComponent(query)}',
        requiresAuth: true,
      );
      final data = response['data'] as Map<String, dynamic>?;

      if (!mounted) return;
      setState(() {
        _searchResponse = data;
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

  void _showVideoUrlDetails(String title, String videoUrl) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, style: const TextStyle(fontSize: 16)),
        content: SelectableText(
          'YouTube Video URL:\n$videoUrl',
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
    final videos = (_searchResponse?['videos'] as List?)
            ?.map((item) => Map<String, dynamic>.from(item))
            .toList() ??
        [];

    return Scaffold(
      appBar: const AppAppBar(title: 'YouTube Upcycling Tutorials'),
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
                      label: 'Search DIY video guides',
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
              if (_isSearching)
                const Expanded(
                  child: Center(
                    child: AppLoadingIndicator(
                      message: 'Fetching YouTube video tutorials...',
                    ),
                  ),
                )
              else if (_errorMessage != null)
                Expanded(
                  child: Center(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: AppColors.errorRed),
                      textAlign: TextAlign.center,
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
                              Icons.video_call_outlined,
                              size: 40,
                              color: AppColors.errorRed,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'YouTube API Key Unconfigured',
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
              else if (_searchResponse != null && videos.isEmpty)
                const Expanded(
                  child: Center(
                    child: Text(
                      'No YouTube tutorials found. Try another query.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              else if (videos.isNotEmpty)
                Expanded(
                  child: ListView.builder(
                    itemCount: videos.length,
                    itemBuilder: (context, index) {
                      final video = videos[index];
                      final title = video['title']?.toString() ?? 'Tutorial';
                      final description =
                          video['description']?.toString() ?? '';
                      final videoUrl = video['video_url']?.toString() ?? '';
                      final thumbnailUrl = video['thumbnail']?.toString() ?? '';

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: AppCard(
                          onTap: () => _showVideoUrlDetails(title, videoUrl),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (thumbnailUrl.isNotEmpty) ...[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.network(
                                    thumbnailUrl,
                                    height: 160,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            const SizedBox.shrink(),
                                  ),
                                ),
                                const SizedBox(height: 10),
                              ],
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
                                description,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                videoUrl,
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
                      'Enter a query above to search DIY video tutorials.',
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
}
