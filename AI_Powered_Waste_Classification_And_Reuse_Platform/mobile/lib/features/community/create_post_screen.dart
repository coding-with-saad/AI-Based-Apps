import 'package:flutter/material.dart';

import '../../core/widgets/app_app_bar.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/app_snackbar.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedCategory = 'Plastic';

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (_titleController.text.trim().length < 3) {
      AppSnackbar.showError(context, 'Title must be at least 3 characters.');
      return;
    }
    if (_descriptionController.text.trim().length < 10) {
      AppSnackbar.showError(
        context,
        'Description must be at least 10 characters.',
      );
      return;
    }

    AppSnackbar.showSuccess(context, 'Post submitted for moderation review!');
    Navigator.pop(context);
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
                onPressed: _handleSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
