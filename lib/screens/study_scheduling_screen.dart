import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/study_provider.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';

class StudySchedulingScreen extends StatefulWidget {
  const StudySchedulingScreen({super.key});

  @override
  State<StudySchedulingScreen> createState() => _StudySchedulingScreenState();
}

class _StudySchedulingScreenState extends State<StudySchedulingScreen> {
  Subject? _selectedSubject;
  Topic? _selectedTopic;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  final _durationController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<StudyProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Schedule Study Session')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Choose Subject'),
            _buildSubjectDropdown(provider),
            const SizedBox(height: 20),
            _buildSectionTitle('Choose Topic'),
            _buildTopicDropdown(),
            const SizedBox(height: 20),
            _buildSectionTitle('Date & Time'),
            _buildDateTimePicker(context),
            const SizedBox(height: 20),
            _buildSectionTitle('Duration (Hours)'),
            TextField(
              controller: _durationController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'e.g. 1.5',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => _handleSchedule(context, provider),
                child: const Text('Schedule Session', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 30),
            _buildSectionTitle('Upcoming Sessions'),
            _buildSessionsList(provider),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildSubjectDropdown(StudyProvider provider) {
    return DropdownButtonFormField<Subject>(
      isExpanded: true,
      value: _selectedSubject,
      decoration: const InputDecoration(border: OutlineInputBorder()),
      hint: const Text('Select Subject'),
      items: provider.subjects.map((s) => DropdownMenuItem(
        value: s, 
        child: Text(s.name, overflow: TextOverflow.ellipsis)
      )).toList(),
      onChanged: (val) {
        setState(() {
          _selectedSubject = val;
          _selectedTopic = null;
        });
      },
    );
  }

  Widget _buildTopicDropdown() {
    return DropdownButtonFormField<Topic>(
      isExpanded: true,
      value: _selectedTopic,
      decoration: const InputDecoration(border: OutlineInputBorder()),
      hint: const Text('Select Topic'),
      items: _selectedSubject?.topics
              .map((t) => DropdownMenuItem(
                value: t, 
                child: Text(t.name, overflow: TextOverflow.ellipsis)
              ))
              .toList() ??
          [],
      onChanged: (val) {
        setState(() => _selectedTopic = val);
      },
    );
  }

  Widget _buildDateTimePicker(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (date != null) setState(() => _selectedDate = date);
            },
            icon: const Icon(Icons.calendar_today),
            label: Text(DateFormat('MMM dd, yyyy').format(_selectedDate)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () async {
              final time = await showTimePicker(
                context: context,
                initialTime: _selectedTime,
              );
              if (time != null) setState(() => _selectedTime = time);
            },
            icon: const Icon(Icons.access_time),
            label: Text(_selectedTime.format(context)),
          ),
        ),
      ],
    );
  }

  Widget _buildSessionsList(StudyProvider provider) {
    if (provider.sessions.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(child: Text('No sessions scheduled yet.')),
      );
    }
    final sortedSessions = List<StudySession>.from(provider.sessions)
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sortedSessions.length,
      itemBuilder: (context, index) {
        final session = sortedSessions[index];
        final subject = provider.subjects.firstWhere((s) => s.id == session.subjectId);
        final topic = subject.topics.firstWhere((t) => t.id == session.topicId);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const Icon(Icons.event, color: AppTheme.primaryColor),
            title: Text(
              '${subject.name}: ${topic.name}', 
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text('${DateFormat('MMM dd, HH:mm').format(session.dateTime)} • ${session.duration}h'),
          ),
        );
      },
    );
  }

  void _handleSchedule(BuildContext context, StudyProvider provider) {
    if (_selectedSubject == null || _selectedTopic == null || _durationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    final duration = double.tryParse(_durationController.text) ?? 0.0;
    if (duration <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid duration')));
      return;
    }

    final scheduledDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    provider.addSession(_selectedSubject!.id, _selectedTopic!.id, scheduledDateTime, duration);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Session Scheduled!')));
    _durationController.clear();
    setState(() {
      _selectedTopic = null;
    });
  }
}
