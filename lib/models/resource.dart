import 'package:cloud_firestore/cloud_firestore.dart';

class Resource {
  static const String collection = 'resources';

  static const String kPatientId = 'patientId';
  static const String kType = 'type';
  static const String kTitle = 'title';
  static const String kDescription = 'description';
  static const String kUrl = 'url';
  static const String kCreatedAt = 'createdAt';

  static const String typeVideo = 'video';
  static const String typeAudio = 'audio';
  static const String typeReading = 'reading';
  static const String typeWebsite = 'website';
  static const String typeDocument = 'document';
  static const String typeOther = 'other';

  final String id;
  final String patientId;
  final String type;
  final String title;
  final String description;
  final String url;
  final Timestamp? createdAt;

  const Resource({
    required this.id,
    required this.patientId,
    this.type = typeOther,
    this.title = '',
    this.description = '',
    this.url = '',
    this.createdAt,
  });

  factory Resource.fromMap(String id, Map<String, dynamic> data) {
    return Resource(
      id: id,
      patientId: data[kPatientId] as String? ?? '',
      type: data[kType] as String? ?? typeOther,
      title: data[kTitle] as String? ?? '',
      description: data[kDescription] as String? ?? '',
      url: data[kUrl] as String? ?? '',
      createdAt: data[kCreatedAt] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      kPatientId: patientId,
      kType: type,
      kTitle: title,
      kDescription: description,
      kUrl: url,
      kCreatedAt: createdAt ?? FieldValue.serverTimestamp(),
    };
  }
}
