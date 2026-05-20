// lib/data/models/chat_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/chat_message.dart';

final class ChatModel {
  const ChatModel({
    required this.id,
    required this.playerId,
    required this.text,
    required this.sentAt,
  });

  factory ChatModel.fromFirestore(
      QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final Map<String, dynamic> data = doc.data();
    return ChatModel(
      id: doc.id,
      playerId: data['playerId'] as String? ?? '',
      text: data['text'] as String? ?? '',
      sentAt: (data['sentAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  final String id;
  final String playerId;
  final String text;
  final DateTime sentAt;

  Map<String, Object> toMap() => <String, Object>{
        'playerId': playerId,
        'text': text,
        'sentAt': Timestamp.fromDate(sentAt),
      };

  ChatMessage toEntity() => ChatMessage(
        id: id,
        playerId: playerId,
        text: text,
        sentAt: sentAt,
      );
}
