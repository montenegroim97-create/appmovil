import 'package:cloud_firestore/cloud_firestore.dart';

class LinkCode {
  static const String collection = 'link_codes';

  static const String kPatientId = 'patientId';
  static const String kCreatedAt = 'createdAt';

  final String code;
  final String patientId;
  final Timestamp? createdAt;

  const LinkCode({
    required this.code,
    required this.patientId,
    this.createdAt,
  });

  factory LinkCode.fromMap(String code, Map<String, dynamic> data) {
    return LinkCode(
      code: code,
      patientId: data[kPatientId] as String? ?? '',
      createdAt: data[kCreatedAt] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      kPatientId: patientId,
      kCreatedAt: createdAt ?? FieldValue.serverTimestamp(),
    };
  }
}
