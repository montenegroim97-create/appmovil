import 'package:cloud_firestore/cloud_firestore.dart';

class Alert {
  static const String collection = 'alerts';

  static const String kPatientId = 'patientId';
  static const String kPsychologistId = 'psychologistId';
  static const String kType = 'type';
  static const String kMessage = 'message';
  static const String kRead = 'read';
  static const String kTimestamp = 'timestamp';

  static const String typeHelpRequest = 'help_request';
  static const String typeInactivity = 'inactivity';
  static const String typeTaskOverdue = 'task_overdue';
  static const String typeCriticalEmotion = 'critical_emotion';

  final String id;
  final String patientId;
  final String psychologistId;
  final String type;
  final String message;
  final bool read;
  final Timestamp? timestamp;

  const Alert({
    required this.id,
    required this.patientId,
    required this.psychologistId,
    this.type = typeHelpRequest,
    this.message = '',
    this.read = false,
    this.timestamp,
  });

  factory Alert.fromMap(String id, Map<String, dynamic> data) {
    return Alert(
      id: id,
      patientId: data[kPatientId] as String? ?? '',
      psychologistId: data[kPsychologistId] as String? ?? '',
      type: data[kType] as String? ?? typeHelpRequest,
      message: data[kMessage] as String? ?? '',
      read: data[kRead] as bool? ?? false,
      timestamp: data[kTimestamp] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      kPatientId: patientId,
      kPsychologistId: psychologistId,
      kType: type,
      kMessage: message,
      kRead: read,
      kTimestamp: timestamp ?? FieldValue.serverTimestamp(),
    };
  }

  Alert copyWith({
    String? id,
    String? patientId,
    String? psychologistId,
    String? type,
    String? message,
    bool? read,
    Timestamp? timestamp,
  }) {
    return Alert(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      psychologistId: psychologistId ?? this.psychologistId,
      type: type ?? this.type,
      message: message ?? this.message,
      read: read ?? this.read,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
