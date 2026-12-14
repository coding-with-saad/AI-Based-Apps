import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../scan/scan_history_view.dart';
import 'project_list_view.dart';

class ProjectsScreen extends StatelessWidget {
  const ProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Eco Activity & Projects'),
          backgroundColor: AppColors.forestGreen,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: AppColors.mintGreen,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Scan History'),
              Tab(text: 'In Progress'),
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            ScanHistoryView(),
            ProjectListView(targetStatus: 'in_progress'),
            ProjectListView(targetStatus: 'completed'),
          ],
        ),
      ),
    );
  }
}
