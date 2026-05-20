import 'package:ather/domain/entities/chat_message.dart';
import 'package:ather/domain/repositories/i_chat_repository.dart';
import 'package:ather/data/datasources/chat_remote_source.dart';
import 'package:ather/data/models/chat_model.dart';

final class ChatRepositoryImpl implements IChatRepository {
  const ChatRepositoryImpl(this._source);
  final ChatRemoteSource _source;

  @override
  Stream<List<ChatMessage>> watchMessages({
    required String shardId,
    int limit = 50,
  }) =>
      _source.watchMessages(shardId: shardId, limit: limit).map(
          (List<ChatModel> models) =>
              models.map((ChatModel m) => m.toEntity()).toList());

  @override
  Future<void> sendMessage({
    required String shardId,
    required ChatMessage message,
  }) =>
      _source.sendMessage(
        shardId: shardId,
        model: ChatModel(
          id: message.id,
          playerId: message.playerId,
          text: message.text,
          sentAt: message.sentAt,
        ),
      );
}
