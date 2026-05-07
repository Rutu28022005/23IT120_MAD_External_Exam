import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/study_provider.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';

class StudyProgressScreen extends StatelessWidget {
  const StudyProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Track Progress')),
      body: Consumer<StudyProvider>(
        builder: (context, provider, child) {
          if (provider.subjects.isEmpty) {
            return const Center(child: Text('Add subjects to track progress.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.subjects.length,
            itemBuilder: (context, index) {
              final subject = provider.subjects[index];
              return _SubjectProgressCard(subject: subject);
            },
          );
        },
      ),
    );
  }
}

class _SubjectProgressCard extends StatelessWidget {
  final Subject subject;

  const _SubjectProgressCard({required this.subject});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        subject.name, 
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('${subject.completionPercentage.toStringAsFixed(0)}%', style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: subject.completionPercentage / 100,
                  backgroundColor: AppTheme.surfaceColor,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),
          const Divider(height: 0),
          ...subject.topics.map((topic) => ListTile(
            title: Text(topic.name),
            subtitle: Text('${topic.estimatedTime}h estimated'),
            trailing: PopupMenuButton<TopicStatus>(
              initialValue: topic.status,
              onSelected: (status) {
                Provider.of<StudyProvider>(context, listen: false).updateTopicStatus(subject.id, topic.id, status);
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: TopicStatus.notStarted, child: Text('Not Started')),
                const PopupMenuItem(value: TopicStatus.inProgress, child: Text('In Progress')),
                const PopupMenuItem(value: TopicStatus.completed, child: Text('Completed')),
              ],
              child: _StatusBadge(status: topic.status),
            ),
          )),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final TopicStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (status) {
      case TopicStatus.notStarted:
        color = Colors.grey;
        label = 'Not Started';
        break;
      case TopicStatus.inProgress:
        color = Colors.blue;
        label = 'In Progress';
        break;
      case TopicStatus.completed:
        color = Colors.green;
        label = 'Completed';
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
          const Icon(Icons.arrow_drop_down, size: 16),
        ],
      ),
    );
  }
}
