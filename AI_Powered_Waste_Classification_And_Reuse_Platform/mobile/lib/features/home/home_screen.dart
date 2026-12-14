import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_app_bar.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_loading_indicator.dart';
import '../../providers/auth_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiClient _apiClient = ApiClient();

  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _progressData;

  @override
  void initState() {
    super.initState();
    _fetchEcoProgress();
  }

  Future<void> _fetchEcoProgress() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _apiClient.get('/eco-progress');
      final data = response['data'] as Map<String, dynamic>?;

      setState(() {
        _progressData = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    final totalScans = _progressData?['total_scans'] ?? 0;
    final completedProjects = _progressData?['completed_projects'] ?? 0;
    final inProgressProjects = _progressData?['in_progress_projects'] ?? 0;
    final ecoPoints =
        _progressData?['eco_points'] ?? (user?['eco_points'] ?? 0);
    final wasteDivertedKg = _progressData?['waste_diverted_kg'] ?? 0.0;
    final unlockedBadges = List<String>.from(
      _progressData?['unlocked_badges'] ?? [],
    );

    return Scaffold(
      appBar: const AppAppBar(title: 'GreenGuardian AI', showBackButton: false),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchEcoProgress,
          color: AppColors.forestGreen,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Welcome & Eco Points Card
                AppCard(
                  backgroundColor: AppColors.lightMint,
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.forestGreen,
                        child: Icon(Icons.eco, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello, ${user?['username'] ?? 'Eco Warrior'}!',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.forestGreen,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Eco Points: $ecoPoints pts',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.emeraldGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.refresh,
                          color: AppColors.forestGreen,
                        ),
                        tooltip: 'Refresh metrics',
                        onPressed: _fetchEcoProgress,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Loading State
                if (_isLoading) ...[
                  const AppCard(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 20.0),
                      child: AppLoadingIndicator(
                        message: 'Syncing real eco progress metrics...',
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Error State
                if (_errorMessage != null && !_isLoading) ...[
                  AppCard(
                    backgroundColor: const Color(0xFFFFEBEE),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: AppColors.errorRed,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Network sync error: $_errorMessage',
                            style: const TextStyle(
                              color: AppColors.errorRed,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _fetchEcoProgress,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Real Eco Statistics Grid
                if (!_isLoading) ...[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Your Real Sustainability Impact',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _buildStatTile(
                              icon: Icons.qr_code_scanner_rounded,
                              label: 'Waste Scans',
                              value: '$totalScans',
                              color: Colors.blue,
                            ),
                            const SizedBox(width: 12),
                            _buildStatTile(
                              icon: Icons.handyman_rounded,
                              label: 'In Progress',
                              value: '$inProgressProjects',
                              color: Colors.amber.shade800,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _buildStatTile(
                              icon: Icons.task_alt_rounded,
                              label: 'Completed',
                              value: '$completedProjects',
                              color: AppColors.forestGreen,
                            ),
                            const SizedBox(width: 12),
                            _buildStatTile(
                              icon: Icons.scale_rounded,
                              label: 'Est. Waste Diverted',
                              value: '${wasteDivertedKg} kg',
                              color: Colors.purple,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Eco Badges Section
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.workspace_premium_rounded,
                              color: AppColors.forestGreen,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Achievements & Badges',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildBadgeChip(
                              name: 'First Scan',
                              isUnlocked: unlockedBadges.contains('First Scan'),
                            ),
                            _buildBadgeChip(
                              name: 'Waste Inspector',
                              isUnlocked: unlockedBadges.contains(
                                'Waste Inspector',
                              ),
                            ),
                            _buildBadgeChip(
                              name: 'Upcycling Starter',
                              isUnlocked: unlockedBadges.contains(
                                'Upcycling Starter',
                              ),
                            ),
                            _buildBadgeChip(
                              name: 'Eco Master',
                              isUnlocked: unlockedBadges.contains('Eco Master'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Quick Scan CTA Banner
                AppCard(
                  child: Column(
                    children: [
                      const Icon(
                        Icons.camera_enhance_rounded,
                        size: 44,
                        color: AppColors.forestGreen,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'AI Waste Scanner',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Snap a photo of any waste item to identify it and get instant upcycling ideas.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      AppButton(
                        text: 'Scan New Waste Item',
                        icon: Icons.camera_alt,
                        onPressed: () {
                          // Tab switching handled by main shell navigation
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Sustainability Tip Card
                const AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.lightbulb_outline,
                            color: AppColors.warningAmber,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Sustainability Tip of the Day',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Rinsing out plastic containers before recycling prevents food residue contamination and increases recyclability success!',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatTile({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadgeChip({required String name, required bool isUnlocked}) {
    return Chip(
      avatar: Icon(
        isUnlocked ? Icons.check_circle_rounded : Icons.lock_outline_rounded,
        size: 16,
        color: isUnlocked ? AppColors.forestGreen : Colors.grey,
      ),
      label: Text(
        name,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isUnlocked ? FontWeight.bold : FontWeight.normal,
          color: isUnlocked ? AppColors.forestGreen : Colors.grey.shade700,
        ),
      ),
      backgroundColor: isUnlocked ? AppColors.lightMint : Colors.grey.shade200,
    );
  }
}
