import 'package:cloud_firestore/cloud_firestore.dart';

class Appointment {
  static const String collection = 'appointments';

  static const String kPsychologistId = 'psychologistId';
  static const String kPatientId = 'patientId';
  static const String kPatientName = 'patientName';
  static const String kDateTime = 'dateTime';
  static const String kModality = 'modality';
  static const String kObservations = 'observations';
  static const String kStatus = 'status';
  static const String kCreatedAt = 'createdAt';

  static const String modalityPresencial = 'presencial';
  static const String modalityOnline = 'online';

  static const String statusScheduled = 'scheduled';
  static const String statusCompleted = 'completed';
  static const String statusCancelled = 'cancelled';

  final String id;
  final String psychologistId;
  final String patientId;
  final String patientName;
  final Timestamp? dateTime;
  final String modality;
  final String observations;
  final String status;
  final Timestamp? createdAt;

  const Appointment({
    required this.id,
    required this.psychologistId,
    required this.patientId,
    this.patientName = '',
    this.dateTime,
    this.modality = modalityPresencial,
    this.observations = '',
    this.status = statusScheduled,
    this.createdAt,
  });

  factory Appointment.fromMap(String id, Map<String, dynamic> data) {
    return Appointment(
      id: id,
      psychologistId: data[kPsychologistId] as String? ?? '',
      patientId: data[kPatientId] as String? ?? '',
      patientName: data[kPatientName] as String? ?? '',
      dateTime: data[kDateTime] as Timestamp?,
      modality: data[kModality] as String? ?? modalityPresencial,
      observations: data[kObservations] as String? ?? '',
      status: data[kStatus] as String? ?? statusScheduled,
      createdAt: data[kCreatedAt] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      kPsychologistId: psychologistId,
      kPatientId: patientId,
      kPatientName: patientName,
      kDateTime: dateTime,
      kModality: modality,
      kObservations: observations,
      kStatus: status,
      kCreatedAt: createdAt ?? FieldValue.serverTimestamp(),
    };
  }

  Appointment copyWith({
    String? id,
    String? psychologistId,
    String? patientId,
    String? patientName,
    Timestamp? dateTime,
    String? modality,
    String? observations,
    String? status,
    Timestamp? createdAt,
  }) {
    return Appointment(
      id: id ?? this.id,
      psychologistId: psychologistId ?? this.psychologistId,
      patientId: patientId ?? this.patientId,
      patientName: patientName ?? this.patientName,
      dateTime: dateTime ?? this.dateTime,
      modality: modality ?? this.modality,
      observations: observations ?? this.observations,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
