// lib/domain/repositories/i_raid_repository.dart
import '../entities/raid_join_result.dart';
import '../entities/raid_slot.dart';

abstract interface class IRaidRepository {
  Future<RaidJoinResult> joinRaid({required String playerId});
  Stream<RaidSlot> watchRaid();
  Future<void> resetRaid();
}
