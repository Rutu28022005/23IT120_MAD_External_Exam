import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/study_provider.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class SearchFilterScreen extends StatefulWidget {
  const SearchFilterScreen({super.key});

  @override
  State<SearchFilterScreen> createState() => _SearchFilterScreenState();
}

class _SearchFilterScreenState extends State<SearchFilterScreen> {
  String _query = '';
  TopicStatus? _statusFilter;
  Subject? _subjectFilter;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<StudyProvider>(context);
    final results = provider.searchTopics(
      _query,
      subjectId: _subjectFilter?.id,
      status: _statusFilter,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search & Filter'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (val) => setState(() => _query = val),
              decoration: InputDecoration(
                hintText: 'Search topics...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: AppTheme.surfaceColor,
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildFilterChip(
                  label: _statusFilter == null ? 'All Status' : _statusFilter.toString().split('.').last,
                  onTap: _showStatusPicker,
                  isActive: _statusFilter != null,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: _subjectFilter == null ? 'All Subjects' : _subjectFilter!.name,
                  onTap: () => _showSubjectPicker(provider),
                  isActive: _subjectFilter != null,
                ),
                if (_statusFilter != null || _subjectFilter != null || _query.isNotEmpty)
                  TextButton(
                    onPressed: () => setState(() {
                      _query = '';
                      _statusFilter = null;
                      _subjectFilter = null;
                    }),
                    child: const Text('Clear All'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: results.isEmpty
                ? const Center(child: Text('No topics found.'))
                : ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final topic = results[index];
                      final subject = provider.subjects.firstWhere((s) => s.id == topic.subjectId);
                      return ListTile(
                        title: Text(topic.name),
                        subtitle: Text(subject.name),
                        trailing: _StatusBadge(status: topic.status),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({required String label, required VoidCallback onTap, required bool isActive}) {
    return ActionChip(
      label: Text(label),
      onPressed: onTap,
      backgroundColor: isActive ? AppTheme.primaryColor : AppTheme.surfaceColor,
      labelStyle: TextStyle(color: isActive ? Colors.white : AppTheme.textSecondary),
    );
  }

  void _showStatusPicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          ListTile(title: const Text('All Status'), onTap: () => _setStatus(null)),
          ListTile(title: const Text('Not Started'), onTap: () => _setStatus(TopicStatus.notStarted)),
          ListTile(title: const Text('In Progress'), onTap: () => _setStatus(TopicStatus.inProgress)),
          ListTile(title: const Text('Completed'), onTap: () => _setStatus(TopicStatus.completed)),
        ],
      ),
    );
  }

  void _setStatus(TopicStatus? status) {
    setState(() => _statusFilter = status);
    Navigator.pop(context);
  }

  void _showSubjectPicker(StudyProvider provider) {
    showModalBottomSheet(
      context: context,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          ListTile(title: const Text('All Subjects'), onTap: () => _setSubject(null)),
          ...provider.subjects.map((s) => ListTile(
                title: Text(s.name),
                onTap: () => _setSubject(s),
              )),
        ],
      ),
    );
  }

  void _setSubject(Subject? subject) {
    setState(() => _subjectFilter = subject);
    Navigator.pop(context);
  }
}

class _StatusBadge extends StatelessWidget {
  final TopicStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color = status == TopicStatus.completed ? Colors.green : (status == TopicStatus.inProgress ? Colors.blue : Colors.grey);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
      child: Text(status.toString().split('.').last, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}
