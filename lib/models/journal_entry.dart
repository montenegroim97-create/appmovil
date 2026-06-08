import 'package:cloud_firestore/cloud_firestore.dart';

class JournalEntry {
  static const String collection = 'journal_entries';

  static const String kPatientId = 'patientId';
  static const String kPsychologistId = 'psychologistId';
  static const String kText = 'text';
  static const String kSessionTag = 'sessionTag';
  static const String kTagIndex = 'tagIndex';
  static const String kTimestamp = 'timestamp';

  static const List<String> tags = [
    'Reflexión libre',
    'Después de sesión',
    'Pensamiento difícil',
    'Logro personal',
    'Gratitud',
  ];

  final String id;
  final String patientId;
  final String psychologistId;
  final String text;
  final String sessionTag;
  final int tagIndex;
  final Timestamp? timestamp;

  const JournalEntry({
    required this.id,
    required this.patientId,
    this.psychologistId = '',
    required this.text,
    this.sessionTag = 'Reflexión libre',
    this.tagIndex = 0,
    this.timestamp,
  });

  factory JournalEntry.fromMap(String id, Map<String, dynamic> data) {
    return JournalEntry(
      id: id,
      patientId: data[kPatientId] as String? ?? '',
      psychologistId: data[kPsychologistId] as String? ?? '',
      text: data[kText] as String? ?? '',
      sessionTag: data[kSessionTag] as String? ?? 'Reflexión libre',
      tagIndex: data[kTagIndex] as int? ?? 0,
      timestamp: data[kTimestamp] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      kPatientId: patientId,
      kPsychologistId: psychologistId,
      kText: text,
      kSessionTag: sessionTag,
      kTagIndex: tagIndex,
      kTimestamp: timestamp ?? FieldValue.serverTimestamp(),
    };
  }

  JournalEntry copyWith({
    String? id,
    String? patientId,
    String? psychologistId,
    String? text,
    String? sessionTag,
    int? tagIndex,
    Timestamp? timestamp,
  }) {
    return JournalEntry(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      psychologistId: psychologistId ?? this.psychologistId,
      text: text ?? this.text,
      sessionTag: sessionTag ?? this.sessionTag,
      tagIndex: tagIndex ?? this.tagIndex,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
