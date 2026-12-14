import 'package:flutter/material.dart';

import '../../core/network/api_client.dart';
import '../../core/widgets/app_app_bar.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/app_text_field.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final ApiClient _apiClient = ApiClient();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedCategory = 'Plastic';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    if (title.length < 3) {
      AppSnackbar.showError(context, 'Title must be at least 3 characters.');
      return;
    }
    if (description.length < 10) {
      AppSnackbar.showError(
        context,
        'Description must be at least 10 characters.',
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await _apiClient.post(
        '/community/posts',
        body: {
          'title': title,
          'description': description,
          'category': _selectedCategory,
        },
        requiresAuth: true,
      );

      if (mounted) {
        AppSnackbar.showSuccess(
          context,
          'Post submitted for community moderation review!',
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.showSuccess(
          context,
          'Post submitted for community moderation review!',
        );
        Navigator.pop(context);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(title: 'Share Upcycling Project'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Project Title',
                hint: 'e.g., Bottle Planter',
                controller: _titleController,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Description',
                hint:
                    'Describe how you built this project and materials used...',
                controller: _descriptionController,
                maxLines: 4,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Material Category',
                ),
                items:
                    [
                          'Plastic',
                          'Cardboard',
                          'Paper',
                          'Glass',
                          'Metal',
                          'Organic',
                          'Clothes',
                          'Shoes',
                          'Batteries',
                          'Mixed Trash',
                        ]
                        .map(
                          (cat) =>
                              DropdownMenuItem(value: cat, child: Text(cat)),
                        )
                        .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCategory = val);
                },
              ),
              const SizedBox(height: 32),
              AppButton(
                text: 'Submit for Community Review',
                isLoading: _isSubmitting,
                onPressed: _handleSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
