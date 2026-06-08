import 'package:cloud_firestore/cloud_firestore.dart';

class EmotionRecord {
  static const String collection = 'emotion_records';

  static const String kPatientId = 'patientId';
  static const String kPsychologistId = 'psychologistId';
  static const String kEmotion = 'emotion';
  static const String kIntensity = 'intensity';
  static const String kTrigger = 'trigger';
  static const String kComment = 'comment';
  static const String kTimestamp = 'timestamp';
  static const String kDate = 'date';

  static const List<String> emotions = [
    'Alegría',
    'Calma',
    'Tranquilidad',
    'Tristeza',
    'Ansiedad',
    'Estrés',
    'Enojo',
    'Miedo',
    'Confusión',
    'Soledad',
  ];

  static const List<String> triggers = [
    'Situación familiar',
    'Problemas en el trabajo / estudio',
    'Conflicto con otra persona',
    'Preocupación económica',
    'Salud propia o de alguien cercano',
    'Recuerdo o pensamiento',
    'Sin causa aparente',
    'Otro',
  ];

  final String id;
  final String patientId;
  final String psychologistId;
  final String emotion;
  final int intensity;
  final String trigger;
  final String comment;
  final Timestamp? timestamp;
  final String date;

  const EmotionRecord({
    required this.id,
    required this.patientId,
    this.psychologistId = '',
    required this.emotion,
    this.intensity = 5,
    this.trigger = 'Sin causa aparente',
    this.comment = '',
    this.timestamp,
    required this.date,
  });

  factory EmotionRecord.fromMap(String id, Map<String, dynamic> data) {
    return EmotionRecord(
      id: id,
      patientId: data[kPatientId] as String? ?? '',
      psychologistId: data[kPsychologistId] as String? ?? '',
      emotion: data[kEmotion] as String? ?? '',
      intensity: data[kIntensity] as int? ?? 5,
      trigger: data[kTrigger] as String? ?? 'Sin causa aparente',
      comment: data[kComment] as String? ?? '',
      timestamp: data[kTimestamp] as Timestamp?,
      date: data[kDate] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      kPatientId: patientId,
      kPsychologistId: psychologistId,
      kEmotion: emotion,
      kIntensity: intensity,
      kTrigger: trigger,
      kComment: comment,
      kTimestamp: timestamp ?? FieldValue.serverTimestamp(),
      kDate: date,
    };
  }

  EmotionRecord copyWith({
    String? id,
    String? patientId,
    String? psychologistId,
    String? emotion,
    int? intensity,
    String? trigger,
    String? comment,
    Timestamp? timestamp,
    String? date,
  }) {
    return EmotionRecord(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      psychologistId: psychologistId ?? this.psychologistId,
      emotion: emotion ?? this.emotion,
      intensity: intensity ?? this.intensity,
      trigger: trigger ?? this.trigger,
      comment: comment ?? this.comment,
      timestamp: timestamp ?? this.timestamp,
      date: date ?? this.date,
    );
  }
}
