/// lib/domain/entities/chat_message.dart
final class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.playerId,
    required this.text,
    required this.sentAt,
  });

  final String id;
  final String playerId;
  final String text;
  final DateTime sentAt;
}
