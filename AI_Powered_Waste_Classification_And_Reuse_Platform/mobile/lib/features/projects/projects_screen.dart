import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../scan/scan_history_view.dart';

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
            Center(child: Text('No active upcycling projects yet. Scan waste to begin!')),
            Center(child: Text('No completed upcycling projects yet.')),
          ],
        ),
      ),
    );
  }
}
