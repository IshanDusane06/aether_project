import 'package:ather/domain/entities/chat_message.dart';

abstract interface class IChatRepository {
  /// Returns a stream of the latest [limit] messages for [shardId].
  /// Sharding is the cost-control mechanism (see README).
  Stream<List<ChatMessage>> watchMessages({
    required String shardId,
    int limit = 50,
  });

  Future<void> sendMessage({
    required String shardId,
    required ChatMessage message,
  });
}
