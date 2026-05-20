import '../entities/chat_message.dart';
import '../repositories/i_chat_repository.dart';

final class WatchChatUseCase {
  const WatchChatUseCase(this._repository);
  final IChatRepository _repository;

  Stream<List<ChatMessage>> call({required String shardId}) =>
      _repository.watchMessages(shardId: shardId);
}
