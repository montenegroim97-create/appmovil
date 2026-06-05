import 'package:cloud_firestore/cloud_firestore.dart';

class TaskEvidence {
  static const String collection = 'task_evidences';

  static const String kTaskId = 'taskId';
  static const String kContent = 'content';
  static const String kType = 'type';
  static const String kCreatedAt = 'createdAt';

  final String id;
  final String taskId;
  final String content;
  final String type;
  final Timestamp? createdAt;

  const TaskEvidence({
    required this.id,
    required this.taskId,
    this.content = '',
    this.type = 'text',
    this.createdAt,
  });

  factory TaskEvidence.fromMap(String id, Map<String, dynamic> data) {
    return TaskEvidence(
      id: id,
      taskId: data[kTaskId] as String? ?? '',
      content: data[kContent] as String? ?? '',
      type: data[kType] as String? ?? 'text',
      createdAt: data[kCreatedAt] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      kTaskId: taskId,
      kContent: content,
      kType: type,
      kCreatedAt: createdAt ?? FieldValue.serverTimestamp(),
    };
  }
}
