import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  static const String collection = 'users';

  static const String kRole = 'role';
  static const String kEmail = 'email';
  static const String kFirstName = 'firstName';
  static const String kLastName = 'lastName';
  static const String kDisplayName = 'displayName';
  static const String kCreatedAt = 'createdAt';
  static const String kPsychologistId = 'psychologistId';
  static const String kLinkCode = 'linkCode';
  static const String kDiagnosis = 'diagnosis';
  static const String kTreatmentStatus = 'treatmentStatus';
  static const String kTreatmentGoals = 'treatmentGoals';
  static const String kLastEmotionDate = 'lastEmotionDate';
  static const String kFcmToken = 'fcmToken';

  static const String rolePatient = 'patient';
  static const String rolePsychologist = 'psychologist';

  static const List<String> treatmentStatuses = [
    'active',
    'inactive',
    'discharged',
    'on_hold',
  ];

  final String id;
  final String role;
  final String email;
  final String firstName;
  final String lastName;
  final String displayName;
  final Timestamp? createdAt;
  final String? psychologistId;
  final String? linkCode;
  final String? diagnosis;
  final String? treatmentStatus;
  final String? treatmentGoals;
  final String? lastEmotionDate;
  final String? fcmToken;

  const AppUser({
    required this.id,
    required this.role,
    required this.email,
    this.firstName = '',
    this.lastName = '',
    this.displayName = '',
    this.createdAt,
    this.psychologistId,
    this.linkCode,
    this.diagnosis,
    this.treatmentStatus,
    this.treatmentGoals,
    this.lastEmotionDate,
    this.fcmToken,
  });

  factory AppUser.fromMap(String id, Map<String, dynamic> data) {
    return AppUser(
      id: id,
      role: data[kRole] as String? ?? '',
      email: data[kEmail] as String? ?? '',
      firstName: data[kFirstName] as String? ?? '',
      lastName: data[kLastName] as String? ?? '',
      displayName: data[kDisplayName] as String? ?? '',
      createdAt: data[kCreatedAt] as Timestamp?,
      psychologistId: data[kPsychologistId] as String?,
      linkCode: data[kLinkCode] as String?,
      diagnosis: data[kDiagnosis] as String?,
      treatmentStatus: data[kTreatmentStatus] as String?,
      treatmentGoals: data[kTreatmentGoals] as String?,
      lastEmotionDate: data[kLastEmotionDate] as String?,
      fcmToken: data[kFcmToken] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      kRole: role,
      kEmail: email,
      kFirstName: firstName,
      kLastName: lastName,
      kDisplayName: displayName,
      kCreatedAt: createdAt ?? FieldValue.serverTimestamp(),
      if (psychologistId != null) kPsychologistId: psychologistId,
      if (linkCode != null) kLinkCode: linkCode,
      if (diagnosis != null) kDiagnosis: diagnosis,
      if (treatmentStatus != null) kTreatmentStatus: treatmentStatus,
      if (treatmentGoals != null) kTreatmentGoals: treatmentGoals,
      if (lastEmotionDate != null) kLastEmotionDate: lastEmotionDate,
      if (fcmToken != null) kFcmToken: fcmToken,
    };
  }

  AppUser copyWith({
    String? id,
    String? role,
    String? email,
    String? firstName,
    String? lastName,
    String? displayName,
    Timestamp? createdAt,
    String? psychologistId,
    String? linkCode,
    String? diagnosis,
    String? treatmentStatus,
    String? treatmentGoals,
    String? lastEmotionDate,
    String? fcmToken,
  }) {
    return AppUser(
      id: id ?? this.id,
      role: role ?? this.role,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      displayName: displayName ?? this.displayName,
      createdAt: createdAt ?? this.createdAt,
      psychologistId: psychologistId ?? this.psychologistId,
      linkCode: linkCode ?? this.linkCode,
      diagnosis: diagnosis ?? this.diagnosis,
      treatmentStatus: treatmentStatus ?? this.treatmentStatus,
      treatmentGoals: treatmentGoals ?? this.treatmentGoals,
      lastEmotionDate: lastEmotionDate ?? this.lastEmotionDate,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }
}
