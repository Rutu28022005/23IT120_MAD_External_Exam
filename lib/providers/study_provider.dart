import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../services/hive_service.dart';

class StudyProvider with ChangeNotifier {
  List<Subject> _subjects = [];
  List<StudySession> _sessions = [];
  final _uuid = const Uuid();

  List<Subject> get subjects => _subjects;
  List<StudySession> get sessions => _sessions;

  StudyProvider() {
    loadData();
  }

  void loadData() {
    final subjectBox = HiveService.getSubjectBox();
    final sessionBox = HiveService.getSessionBox();

    _subjects = subjectBox.values.toList();
    _sessions = sessionBox.values.toList();
    notifyListeners();
  }

  // --- Subject & Topic Management ---
  Future<void> addSubject(String name) async {
    final subject = Subject(
      id: _uuid.v4(),
      name: name,
      topics: [],
    );
    _subjects.add(subject);
    await HiveService.getSubjectBox().put(subject.id, subject);
    notifyListeners();
  }

  Future<void> addTopic(String subjectId, String name, double estimatedTime) async {
    final index = _subjects.indexWhere((s) => s.id == subjectId);
    if (index != -1) {
      final topic = Topic(
        id: _uuid.v4(),
        name: name,
        estimatedTime: estimatedTime,
        subjectId: subjectId,
      );
      _subjects[index].topics.add(topic);
      await _subjects[index].save();
      notifyListeners();
    }
  }

  Future<void> updateTopicStatus(String subjectId, String topicId, TopicStatus status) async {
    final sIndex = _subjects.indexWhere((s) => s.id == subjectId);
    if (sIndex != -1) {
      final tIndex = _subjects[sIndex].topics.indexWhere((t) => t.id == topicId);
      if (tIndex != -1) {
        _subjects[sIndex].topics[tIndex].status = status;
        await _subjects[sIndex].save();
        notifyListeners();
      }
    }
  }

  // --- Scheduling ---
  Future<void> addSession(String subjectId, String topicId, DateTime dateTime, double duration) async {
    final session = StudySession(
      id: _uuid.v4(),
      subjectId: subjectId,
      topicId: topicId,
      dateTime: dateTime,
      duration: duration,
    );
    _sessions.add(session);
    await HiveService.getSessionBox().put(session.id, session);
    notifyListeners();
  }

  // --- Statistics & Insights ---
  int get totalSubjects => _subjects.length;
  
  int get completedTopics {
    int count = 0;
    for (var s in _subjects) {
      count += s.topics.where((t) => t.status == TopicStatus.completed).length;
    }
    return count;
  }

  int get pendingTopics {
    int count = 0;
    for (var s in _subjects) {
      count += s.topics.where((t) => t.status != TopicStatus.completed).length;
    }
    return count;
  }

  double get overallProgress {
    int total = 0;
    int completed = 0;
    for (var s in _subjects) {
      total += s.topics.length;
      completed += s.topics.where((t) => t.status == TopicStatus.completed).length;
    }
    return total == 0 ? 0 : (completed / total);
  }

  Subject? get lowestCompletionSubject {
    if (_subjects.isEmpty) return null;
    Subject? lowest;
    double minPerc = 101.0;
    for (var s in _subjects) {
      if (s.completionPercentage < minPerc) {
        minPerc = s.completionPercentage;
        lowest = s;
      }
    }
    return lowest;
  }

  Topic? get suggestedNextTopic {
    final lowest = lowestCompletionSubject;
    if (lowest == null || lowest.topics.isEmpty) return null;
    try {
      return lowest.topics.firstWhere((t) => t.status != TopicStatus.completed);
    } catch (e) {
      return null;
    }
  }

  // --- Search & Filter ---
  List<Topic> searchTopics(String query, {String? subjectId, TopicStatus? status}) {
    List<Topic> allTopics = [];
    for (var s in _subjects) {
      if (subjectId != null && s.id != subjectId) continue;
      allTopics.addAll(s.topics);
    }

    return allTopics.where((t) {
      final matchesQuery = t.name.toLowerCase().contains(query.toLowerCase());
      final matchesStatus = status == null || t.status == status;
      return matchesQuery && matchesStatus;
    }).toList();
  }
}
