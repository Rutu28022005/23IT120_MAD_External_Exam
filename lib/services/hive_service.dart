import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/models.dart';

class HiveService {
  static const String subjectsBox = 'subjects';
  static const String sessionsBox = 'sessions';

  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Register adapters
    Hive.registerAdapter(SubjectAdapter());
    Hive.registerAdapter(TopicStatusAdapter());
    Hive.registerAdapter(TopicAdapter());
    Hive.registerAdapter(StudySessionAdapter());

    // Open boxes
    await Hive.openBox<Subject>(subjectsBox);
    await Hive.openBox<StudySession>(sessionsBox);
  }

  static Box<Subject> getSubjectBox() => Hive.box<Subject>(subjectsBox);
  static Box<StudySession> getSessionBox() => Hive.box<StudySession>(sessionsBox);
}
