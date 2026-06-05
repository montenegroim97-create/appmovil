import 'package:cloud_firestore/cloud_firestore.dart';

class TherapyTask {
  static const String collection = 'tasks';

  static const String kPatientId = 'patientId';
  static const String kPsychologistId = 'psychologistId';
  static const String kTitle = 'title';
  static const String kDescription = 'description';
  static const String kType = 'type';
  static const String kPreset = 'preset';
  static const String kUrl = 'url';
  static const String kNotes = 'notes';
  static const String kStatus = 'status';
  static const String kEvidence = 'evidence';
  static const String kReviewed = 'reviewed';
  static const String kDueDate = 'dueDate';
  static const String kCreatedAt = 'createdAt';
  static const String kCompletedAt = 'completedAt';

  static const String statusPending = 'pending';
  static const String statusInProgress = 'in_progress';
  static const String statusCompleted = 'completed';

  static const List<String> types = [
    'breathing',
    'relaxation',
    'video',
    'audio',
    'reading',
    'custom',
  ];

  final String id;
  final String patientId;
  final String psychologistId;
  final String title;
  final String description;
  final String type;
  final String? preset;
  final String url;
  final String notes;
  final String status;
  final bool evidence;
  final bool reviewed;
  final Timestamp? dueDate;
  final Timestamp? createdAt;
  final Timestamp? completedAt;

  const TherapyTask({
    required this.id,
    required this.patientId,
    required this.psychologistId,
    required this.title,
    this.description = '',
    required this.type,
    this.preset,
    this.url = '',
    this.notes = '',
    this.status = statusPending,
    this.evidence = false,
    this.reviewed = false,
    this.dueDate,
    this.createdAt,
    this.completedAt,
  });

  factory TherapyTask.fromMap(String id, Map<String, dynamic> data) {
    return TherapyTask(
      id: id,
      patientId: data[kPatientId] as String? ?? '',
      psychologistId: data[kPsychologistId] as String? ?? '',
      title: data[kTitle] as String? ?? '',
      description: data[kDescription] as String? ?? '',
      type: data[kType] as String? ?? 'breathing',
      preset: data[kPreset] as String?,
      url: data[kUrl] as String? ?? '',
      notes: data[kNotes] as String? ?? '',
      status: data[kStatus] as String? ?? statusPending,
      evidence: data[kEvidence] as bool? ?? false,
      reviewed: data[kReviewed] as bool? ?? false,
      dueDate: data[kDueDate] as Timestamp?,
      createdAt: data[kCreatedAt] as Timestamp?,
      completedAt: data[kCompletedAt] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      kPatientId: patientId,
      kPsychologistId: psychologistId,
      kTitle: title,
      kDescription: description,
      kType: type,
      kStatus: status,
      kEvidence: evidence,
      kReviewed: reviewed,
      kDueDate: dueDate,
      kCreatedAt: createdAt ?? FieldValue.serverTimestamp(),
      kCompletedAt: completedAt,
      if (preset != null) kPreset: preset,
      if (url.isNotEmpty) kUrl: url,
      if (notes.isNotEmpty) kNotes: notes,
    };
  }

  TherapyTask copyWith({
    String? id,
    String? patientId,
    String? psychologistId,
    String? title,
    String? description,
    String? type,
    String? preset,
    String? url,
    String? notes,
    String? status,
    bool? evidence,
    bool? reviewed,
    Timestamp? dueDate,
    Timestamp? createdAt,
    Timestamp? completedAt,
  }) {
    return TherapyTask(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      psychologistId: psychologistId ?? this.psychologistId,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      preset: preset ?? this.preset,
      url: url ?? this.url,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      evidence: evidence ?? this.evidence,
      reviewed: reviewed ?? this.reviewed,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
