/// lib/core/constants.dart
abstract final class AppConstants {
  /// In production, derive this from FirebaseAuth.instance.currentUser!.uid
  static const String currentPlayerId = 'player_dev_001';

  /// Chat shard ID — in production, assign a shard per region or server zone.
  static const String defaultChatShard = 'shard_global_01';

  static const int raidMaxSlots = 15;
  static const int chatMessageLimit = 50;
}
