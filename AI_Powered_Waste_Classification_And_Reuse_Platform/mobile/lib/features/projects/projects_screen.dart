import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class ProjectsScreen extends StatelessWidget {
  const ProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Upcycling Projects'),
          backgroundColor: AppColors.forestGreen,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: AppColors.mintGreen,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'In Progress'),
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            Center(child: Text('No active projects yet. Scan waste to begin!')),
            Center(child: Text('No completed projects yet.')),
          ],
        ),
      ),
    );
  }
}
