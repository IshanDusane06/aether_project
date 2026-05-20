import 'package:ather/injection_container.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/chat_message.dart';

final StreamProviderFamily<List<ChatMessage>, String> chatMessagesProvider =
    StreamProvider.family<List<ChatMessage>, String>((Ref ref, String shardId) {
  return ref.watch(chatRepositoryProvider).watchMessages(shardId: shardId);
});
