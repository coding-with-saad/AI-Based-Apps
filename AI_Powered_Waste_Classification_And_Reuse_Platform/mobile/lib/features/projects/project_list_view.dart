import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_loading_indicator.dart';

class ProjectListView extends StatefulWidget {
  final String targetStatus;

  const ProjectListView({super.key, required this.targetStatus});

  @override
  State<ProjectListView> createState() => _ProjectListViewState();
}

class _ProjectListViewState extends State<ProjectListView> {
  final ApiClient _apiClient = ApiClient();

  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _projects = [];

  final List<String> _categories = [
    'Plastic',
    'Cardboard',
    'Glass',
    'Metal',
    'Clothes',
    'Shoes',
    'Batteries',
    'Organic',
    'Paper',
    'Mixed Trash',
  ];

  @override
  void initState() {
    super.initState();
    _fetchProjects();
  }

  Future<void> _fetchProjects() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _apiClient.get(
        '/projects?status=${widget.targetStatus}',
      );
      final data = response['data'];

      List<Map<String, dynamic>> loadedProjects = [];
      if (data is List) {
        loadedProjects = data
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }

      if (!mounted) return;
      setState(() {
        _projects = loadedProjects;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _updateProjectStatus(
    String projectId,
    String currentTitle,
    String newStatus,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _apiClient.put('/projects/$projectId', body: {'status': newStatus});
      if (!mounted) return;
      final statusText = newStatus == 'completed'
          ? 'Completed'
          : 'Reopened as In Progress';
      messenger.showSnackBar(
        SnackBar(
          content: Text('Project "$currentTitle" marked as $statusText.'),
          backgroundColor: AppColors.forestGreen,
        ),
      );
      _fetchProjects();
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Failed to update project: $e'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  Future<void> _showCreateOrEditDialog({
    Map<String, dynamic>? existingProject,
  }) async {
    final isEdit = existingProject != null;
    final projectId = isEdit
        ? (existingProject['_id']?.toString() ??
              existingProject['id']?.toString())
        : null;

    final titleController = TextEditingController(
      text: isEdit ? existingProject['title']?.toString() : '',
    );
    final notesController = TextEditingController(
      text: isEdit ? existingProject['notes']?.toString() : '',
    );

    String selectedCategory = isEdit
        ? (existingProject['category']?.toString() ?? _categories[0])
        : _categories[0];

    final formKey = GlobalKey<FormState>();
    final messenger = ScaffoldMessenger.of(context);

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            isEdit ? 'Edit Upcycling Project' : 'New Upcycling Project',
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Project Title',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: titleController,
                    decoration: InputDecoration(
                      hintText: 'e.g. Self-Watering Bottle Planter',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter a project title';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Waste Category',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _categories.contains(selectedCategory)
                        ? selectedCategory
                        : _categories[0],
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: _categories
                        .map(
                          (cat) =>
                              DropdownMenuItem(value: cat, child: Text(cat)),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedCategory = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Notes & DIY Steps (Optional)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: notesController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'e.g. Cut bottle in half, add cotton wick',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState?.validate() != true) return;

                final payload = {
                  'title': titleController.text.trim(),
                  'category': selectedCategory,
                  'notes': notesController.text.trim(),
                };

                try {
                  if (isEdit && projectId != null) {
                    await _apiClient.put('/projects/$projectId', body: payload);
                  } else {
                    await _apiClient.post('/projects', body: payload);
                  }

                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                  }

                  if (!mounted) return;
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        isEdit
                            ? 'Project updated successfully.'
                            : 'Project created successfully!',
                      ),
                      backgroundColor: AppColors.forestGreen,
                    ),
                  );

                  _fetchProjects();
                } catch (e) {
                  if (!mounted) return;
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text('Failed to save project: $e'),
                      backgroundColor: AppColors.errorRed,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.forestGreen,
                foregroundColor: Colors.white,
              ),
              child: Text(isEdit ? 'Save Changes' : 'Create Project'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmAndDeleteProject(
    String projectId,
    String projectTitle,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Project'),
        content: Text('Are you sure you want to delete "$projectTitle"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.errorRed),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _apiClient.delete('/projects/$projectId');
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Project "$projectTitle" deleted.'),
          backgroundColor: AppColors.forestGreen,
        ),
      );
      _fetchProjects();
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Failed to delete project: $e'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  String _formatDate(String? isoString) {
    if (isoString == null || isoString.isEmpty) return 'Recent';
    try {
      final dt = DateTime.parse(isoString).toLocal();
      return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return isoString;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isInProgress = widget.targetStatus == 'in_progress';

    if (_isLoading) {
      return const Center(
        child: AppLoadingIndicator(message: 'Loading upcycling projects...'),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: AppColors.errorRed,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              AppButton(text: 'Retry Loading', onPressed: _fetchProjects),
            ],
          ),
        ),
      );
    }

    if (_projects.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isInProgress ? Icons.handyman_rounded : Icons.task_alt_rounded,
                size: 56,
                color: AppColors.forestGreen,
              ),
              const SizedBox(height: 16),
              Text(
                isInProgress
                    ? 'No In-Progress Upcycling Projects'
                    : 'No Completed Upcycling Projects Yet',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isInProgress
                    ? 'Create a new project or explore reuse ideas to start building.'
                    : 'Complete in-progress upcycling tasks to fill your achievements.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              if (isInProgress)
                AppButton(
                  text: 'Create New Project',
                  icon: Icons.add_rounded,
                  onPressed: () => _showCreateOrEditDialog(),
                )
              else
                AppButton(
                  text: 'Refresh Projects',
                  variant: AppButtonVariant.outlined,
                  onPressed: _fetchProjects,
                ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      floatingActionButton: isInProgress
          ? FloatingActionButton.extended(
              onPressed: () => _showCreateOrEditDialog(),
              backgroundColor: AppColors.forestGreen,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('New Project'),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: _fetchProjects,
        color: AppColors.forestGreen,
        child: ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: _projects.length,
          itemBuilder: (context, index) {
            final proj = _projects[index];
            final projId =
                proj['_id']?.toString() ?? proj['id']?.toString() ?? '';
            final title = proj['title']?.toString() ?? 'Upcycling Project';
            final category = proj['category']?.toString() ?? 'General';
            final notes = proj['notes']?.toString() ?? '';
            final dateStr = _formatDate(proj['created_at']?.toString());

            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isInProgress
                                ? AppColors.lightMint
                                : Colors.lightGreen.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isInProgress ? 'In Progress' : 'Completed',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isInProgress
                                  ? AppColors.forestGreen
                                  : Colors.green.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Chip(
                          label: Text(category),
                          backgroundColor: AppColors.lightMint,
                          labelStyle: const TextStyle(
                            color: AppColors.forestGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Created $dateStr',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    if (notes.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        notes,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          icon: Icon(
                            isInProgress
                                ? Icons.task_alt_rounded
                                : Icons.replay_rounded,
                            size: 18,
                            color: AppColors.forestGreen,
                          ),
                          label: Text(
                            isInProgress ? 'Mark Completed' : 'Reopen',
                            style: const TextStyle(
                              color: AppColors.forestGreen,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onPressed: () => _updateProjectStatus(
                            projId,
                            title,
                            isInProgress ? 'completed' : 'in_progress',
                          ),
                        ),
                        TextButton.icon(
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                          label: const Text(
                            'Edit',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                          onPressed: () =>
                              _showCreateOrEditDialog(existingProject: proj),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 20,
                            color: AppColors.errorRed,
                          ),
                          tooltip: 'Delete project',
                          onPressed: () =>
                              _confirmAndDeleteProject(projId, title),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
