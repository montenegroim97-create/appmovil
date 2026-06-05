import 'package:cloud_firestore/cloud_firestore.dart';

class FcmNotification {
  static const String collection = 'notifications';

  static const String kTo = 'to';
  static const String kPsychologistId = 'psychologistId';
  static const String kPatientId = 'patientId';
  static const String kTopic = 'topic';
  static const String kTip = 'tip';
  static const String kTitle = 'title';
  static const String kBody = 'body';
  static const String kTimestamp = 'timestamp';
  static const String kSent = 'sent';

  final String id;
  final String to;
  final String psychologistId;
  final String patientId;
  final String topic;
  final String tip;
  final String title;
  final String body;
  final Timestamp? timestamp;
  final bool sent;

  const FcmNotification({
    required this.id,
    this.to = '',
    this.psychologistId = '',
    this.patientId = '',
    this.topic = '',
    this.tip = '',
    this.title = '',
    this.body = '',
    this.timestamp,
    this.sent = false,
  });

  factory FcmNotification.fromMap(String id, Map<String, dynamic> data) {
    return FcmNotification(
      id: id,
      to: data[kTo] as String? ?? '',
      psychologistId: data[kPsychologistId] as String? ?? '',
      patientId: data[kPatientId] as String? ?? '',
      topic: data[kTopic] as String? ?? '',
      tip: data[kTip] as String? ?? '',
      title: data[kTitle] as String? ?? '',
      body: data[kBody] as String? ?? '',
      timestamp: data[kTimestamp] as Timestamp?,
      sent: data[kSent] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      kTo: to,
      kPsychologistId: psychologistId,
      kPatientId: patientId,
      kTopic: topic,
      kTip: tip,
      kTitle: title,
      kBody: body,
      kTimestamp: timestamp ?? FieldValue.serverTimestamp(),
      kSent: sent,
    };
  }
}
