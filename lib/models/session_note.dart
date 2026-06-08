import 'package:cloud_firestore/cloud_firestore.dart';

class SessionNote {
  static const String collection = 'session_notes';

  static const String kPatientId = 'patientId';
  static const String kPsychologistId = 'psychologistId';
  static const String kObservations = 'observations';
  static const String kEvolution = 'evolution';
  static const String kAgreements = 'agreements';
  static const String kGoals = 'goals';
  static const String kClinicalComments = 'clinicalComments';
  static const String kCreatedAt = 'createdAt';

  final String id;
  final String patientId;
  final String psychologistId;
  final String observations;
  final String evolution;
  final String agreements;
  final String goals;
  final String clinicalComments;
  final Timestamp? createdAt;

  const SessionNote({
    required this.id,
    required this.patientId,
    this.psychologistId = '',
    this.observations = '',
    this.evolution = '',
    this.agreements = '',
    this.goals = '',
    this.clinicalComments = '',
    this.createdAt,
  });

  factory SessionNote.fromMap(String id, Map<String, dynamic> data) {
    return SessionNote(
      id: id,
      patientId: data[kPatientId] as String? ?? '',
      psychologistId: data[kPsychologistId] as String? ?? '',
      observations: data[kObservations] as String? ?? '',
      evolution: data[kEvolution] as String? ?? '',
      agreements: data[kAgreements] as String? ?? '',
      goals: data[kGoals] as String? ?? '',
      clinicalComments: data[kClinicalComments] as String? ?? '',
      createdAt: data[kCreatedAt] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      kPatientId: patientId,
      kPsychologistId: psychologistId,
      kObservations: observations,
      kEvolution: evolution,
      kAgreements: agreements,
      kGoals: goals,
      kClinicalComments: clinicalComments,
      kCreatedAt: createdAt ?? FieldValue.serverTimestamp(),
    };
  }
}
