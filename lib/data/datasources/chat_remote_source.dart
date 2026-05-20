import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ather/data/models/chat_model.dart';

final class ChatRemoteSource {
  ChatRemoteSource({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  /// Watches the latest [limit] messages for [shardId].
  /// Each shard maps to a Firestore sub-collection so reads are isolated.
  Stream<List<ChatModel>> watchMessages({
    required String shardId,
    int limit = 50,
  }) =>
      _firestore
          .collection('chats')
          .doc(shardId)
          .collection('messages')
          .orderBy('sentAt', descending: true)
          .limit(limit)
          .snapshots()
          .map(
            (QuerySnapshot<Map<String, dynamic>> snap) =>
                snap.docs.map(ChatModel.fromFirestore).toList(),
          );

  Future<void> sendMessage({
    required String shardId,
    required ChatModel model,
  }) =>
      _firestore
          .collection('chats')
          .doc(shardId)
          .collection('messages')
          .add(model.toMap());
}
