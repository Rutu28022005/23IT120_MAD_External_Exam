import 'package:hive/hive.dart';

part 'models.g.dart';

@HiveType(typeId: 0)
class Subject extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  List<Topic> topics;

  Subject({
    required this.id,
    required this.name,
    required this.topics,
  });

  double get completionPercentage {
    if (topics == null || topics.isEmpty) return 0.0;
    double totalProgress = 0.0;
    for (var topic in topics) {
      if (topic == null) continue;
      if (topic.status == TopicStatus.completed) {
        totalProgress += 1.0;
      } else if (topic.status == TopicStatus.inProgress) {
        totalProgress += 0.5;
      }
    }
    return (totalProgress / topics.length) * 100;
  }
}

@HiveType(typeId: 1)
enum TopicStatus {
  @HiveField(0)
  notStarted,
  @HiveField(1)
  inProgress,
  @HiveField(2)
  completed,
}

@HiveType(typeId: 2)
class Topic extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  double estimatedTime; // in hours

  @HiveField(3)
  TopicStatus status;

  @HiveField(4)
  final String subjectId;

  Topic({
    required this.id,
    required this.name,
    required this.estimatedTime,
    this.status = TopicStatus.notStarted,
    required this.subjectId,
  });
}

@HiveType(typeId: 3)
class StudySession extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String subjectId;

  @HiveField(2)
  final String topicId;

  @HiveField(3)
  final DateTime dateTime;

  @HiveField(4)
  final double duration; // in hours

  StudySession({
    required this.id,
    required this.subjectId,
    required this.topicId,
    required this.dateTime,
    required this.duration,
  });
}
