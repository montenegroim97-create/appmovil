import 'package:cloud_firestore/cloud_firestore.dart';

class Chat {
  static const String collection = 'messages';

  static const String kParticipants = 'participants';
  static const String kCreatedAt = 'createdAt';
  static const String kLastMessage = 'lastMessage';
  static const String kLastMessageAt = 'lastMessageAt';

  final String id;
  final List<String> participants;
  final Timestamp? createdAt;
  final String lastMessage;
  final Timestamp? lastMessageAt;

  const Chat({
    required this.id,
    required this.participants,
    this.createdAt,
    this.lastMessage = '',
    this.lastMessageAt,
  });

  factory Chat.fromMap(String id, Map<String, dynamic> data) {
    return Chat(
      id: id,
      participants: List<String>.from(data[kParticipants] as List? ?? []),
      createdAt: data[kCreatedAt] as Timestamp?,
      lastMessage: data[kLastMessage] as String? ?? '',
      lastMessageAt: data[kLastMessageAt] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      kParticipants: participants,
      kCreatedAt: createdAt ?? FieldValue.serverTimestamp(),
      kLastMessage: lastMessage,
      kLastMessageAt: lastMessageAt ?? FieldValue.serverTimestamp(),
    };
  }

  Chat copyWith({
    String? id,
    List<String>? participants,
    Timestamp? createdAt,
    String? lastMessage,
    Timestamp? lastMessageAt,
  }) {
    return Chat(
      id: id ?? this.id,
      participants: participants ?? this.participants,
      createdAt: createdAt ?? this.createdAt,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
    );
  }
}

class ChatMessage {
  static const String subcollection = 'chat';

  static const String kSenderId = 'senderId';
  static const String kContent = 'content';
  static const String kType = 'type';
  static const String kTimestamp = 'timestamp';
  static const String kRead = 'read';

  final String id;
  final String senderId;
  final String content;
  final String type;
  final Timestamp? timestamp;
  final bool read;

  const ChatMessage({
    required this.id,
    required this.senderId,
    this.content = '',
    this.type = 'text',
    this.timestamp,
    this.read = false,
  });

  factory ChatMessage.fromMap(String id, Map<String, dynamic> data) {
    return ChatMessage(
      id: id,
      senderId: data[kSenderId] as String? ?? '',
      content: data[kContent] as String? ?? '',
      type: data[kType] as String? ?? 'text',
      timestamp: data[kTimestamp] as Timestamp?,
      read: data[kRead] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      kSenderId: senderId,
      kContent: content,
      kType: type,
      kTimestamp: timestamp ?? FieldValue.serverTimestamp(),
      kRead: read,
    };
  }
}
