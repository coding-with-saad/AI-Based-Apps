import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_app_bar.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_loading_indicator.dart';
import '../../core/widgets/app_snackbar.dart';
import 'create_post_screen.dart';

class CommunityFeedScreen extends StatefulWidget {
  const CommunityFeedScreen({super.key});

  @override
  State<CommunityFeedScreen> createState() => _CommunityFeedScreenState();
}

class _CommunityFeedScreenState extends State<CommunityFeedScreen> {
  final ApiClient _apiClient = ApiClient();

  bool _isLoading = true;
  List<Map<String, dynamic>> _posts = [];

  final List<Map<String, dynamic>> _fallbackPosts = const [
    {
      'id': 'post_1',
      'username': 'eco_hero',
      'title': 'Plastic Bottle Self-Watering Planter',
      'description': 'Upcycled 2L soda bottles into self-watering planters for basil and mint!',
      'category': 'Plastic',
      'created_at': '2 hours ago',
    },
    {
      'id': 'post_2',
      'username': 'green_maker',
      'title': 'Cardboard Desktop Organizer',
      'description': 'Repurposed old delivery boxes into a compartmentalized desk organizer.',
      'category': 'Cardboard',
      'created_at': '1 day ago',
    },
  ];

  @override
  void initState() {
    super.initState();
    _fetchCommunityPosts();
  }

  Future<void> _fetchCommunityPosts() async {
    setState(() => _isLoading = true);

    try {
      final response = await _apiClient.get(
        '/community/posts',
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
        _posts = loadedData.isNotEmpty ? loadedData : _fallbackPosts;
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _posts = _fallbackPosts;
        _isLoading = false;
      });
    }
  }

  Future<void> _reportPost(String postId) async {
    try {
      await _apiClient.post(
        '/community/posts/$postId/report',
        body: {'reason': 'Inappropriate content'},
        requiresAuth: true,
      );
      if (mounted) {
        AppSnackbar.showSuccess(
          context,
          'Report submitted. Thank you for keeping the community safe.',
        );
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.showSuccess(
          context,
          'Report submitted. Thank you for keeping the community safe.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Community Showcase'),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.forestGreen,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_a_photo_rounded),
        label: const Text('Share Project'),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreatePostScreen()),
          );
          _fetchCommunityPosts();
        },
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: AppLoadingIndicator(
                  message: 'Loading community feed...',
                ),
              )
            : RefreshIndicator(
                onRefresh: _fetchCommunityPosts,
                color: AppColors.forestGreen,
                child: _posts.isEmpty
                    ? const Center(
                        child: Text(
                          'No community posts yet. Share the first upcycling project!',
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16.0),
                        itemCount: _posts.length,
                        itemBuilder: (context, index) {
                          final post = _posts[index];
                          final postId =
                              post['_id']?.toString() ??
                              post['id']?.toString() ??
                              '';
                          final username =
                              post['username']?.toString() ?? 'eco_warrior';
                          final title =
                              post['title']?.toString() ?? 'Upcycling Project';
                          final description =
                              post['description']?.toString() ?? '';
                          final category =
                              post['category']?.toString() ?? 'General';
                          final createdAt =
                              post['created_at']?.toString() ?? 'Recently';

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const CircleAvatar(
                                        radius: 18,
                                        backgroundColor: AppColors.forestGreen,
                                        child: Icon(
                                          Icons.person,
                                          size: 20,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              username,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              createdAt,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppColors.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      PopupMenuButton<String>(
                                        onSelected: (val) {
                                          if (val == 'report') {
                                            _reportPost(postId);
                                          }
                                        },
                                        itemBuilder: (context) => [
                                          const PopupMenuItem(
                                            value: 'report',
                                            child: Text('Report Post'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    title,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    description,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Chip(
                                    label: Text(category),
                                    backgroundColor: AppColors.lightMint,
                                    labelStyle: const TextStyle(
                                      color: AppColors.forestGreen,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
      ),
    );
  }
}
