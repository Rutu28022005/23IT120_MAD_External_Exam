import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../providers/study_provider.dart';
import '../theme/app_theme.dart';
import 'subject_management_screen.dart';
import 'study_scheduling_screen.dart';
import 'study_progress_screen.dart';
import 'search_filter_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<StudyProvider>(
        builder: (context, provider, child) {
          return CustomScrollView(
            slivers: [
              _buildAppBar(context),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSummaryCards(provider),
                      const SizedBox(height: 24),
                      _buildProgressSection(provider),
                      const SizedBox(height: 24),
                      _buildPrioritySection(context, provider),
                      const SizedBox(height: 24),
                      _buildNavigationGrid(context),
                      const SizedBox(height: 100), // Space for bottom
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 120.0,
      floating: false,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
        title: Text(
          'Smart Planner',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 24),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.primaryColor.withOpacity(0.2), Colors.transparent],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SearchFilterScreen()),
          ),
          icon: const Icon(Icons.search),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildSummaryCards(StudyProvider provider) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            title: 'Subjects',
            value: provider.totalSubjects.toString(),
            icon: Icons.book_rounded,
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            title: 'Completed',
            value: provider.completedTopics.toString(),
            icon: Icons.check_circle_rounded,
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            title: 'Pending',
            value: provider.pendingTopics.toString(),
            icon: Icons.pending_rounded,
            color: Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressSection(StudyProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Overall Progress', style: AppTheme.darkTheme.textTheme.titleLarge),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      sectionsSpace: 0,
                      centerSpaceRadius: 70,
                      sections: [
                        PieChartSectionData(
                          value: provider.overallProgress * 100,
                          color: AppTheme.primaryColor,
                          radius: 20,
                          showTitle: false,
                        ),
                        PieChartSectionData(
                          value: (1 - provider.overallProgress) * 100,
                          color: AppTheme.surfaceColor.withOpacity(0.5),
                          radius: 20,
                          showTitle: false,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(provider.overallProgress * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                      ),
                      const Text('Completed'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrioritySection(BuildContext context, StudyProvider provider) {
    final lowest = provider.lowestCompletionSubject;
    final suggested = provider.suggestedNextTopic;

    if (lowest == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Preparation Focus', style: AppTheme.darkTheme.textTheme.titleLarge),
        const SizedBox(height: 12),
        Card(
          color: AppTheme.primaryColor.withOpacity(0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: AppTheme.primaryColor.withOpacity(0.3)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: const CircleAvatar(
              backgroundColor: AppTheme.primaryColor,
              child: Icon(Icons.priority_high, color: Colors.white),
            ),
            title: Text('Priority: ${lowest.name}', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(
              suggested != null 
                ? 'Up Next: ${suggested.name}' 
                : 'All topics completed!',
              style: TextStyle(color: Colors.white.withOpacity(0.7)),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${lowest.completionPercentage.toStringAsFixed(0)}%',
                style: const TextStyle(color: AppTheme.errorColor, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _NavCard(
          title: 'Subjects',
          icon: FontAwesomeIcons.bookOpen,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SubjectManagementScreen())),
        ),
        _NavCard(
          title: 'Schedule',
          icon: FontAwesomeIcons.calendarCheck,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StudySchedulingScreen())),
        ),
        _NavCard(
          title: 'Progress',
          icon: FontAwesomeIcons.chartLine,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StudyProgressScreen())),
        ),
        _NavCard(
          title: 'Search',
          icon: FontAwesomeIcons.magnifyingGlass,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchFilterScreen())),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _NavCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _NavCard({required this.title, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FaIcon(icon, size: 28, color: AppTheme.primaryColor),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
