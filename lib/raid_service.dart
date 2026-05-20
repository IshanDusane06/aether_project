// lib/raid_service.dart
//
// Public facade required by the provided test harness.
// The test imports this exact path:
//   import 'package:aether_project/raid_service.dart';
//
// Internally delegates to the clean-arch data layer so the
// architecture stays intact while honouring the test contract.
//
// CONTRACT (must not change — dictated by raid_concurrency_test.dart):
//   - Constructor: RaidService({required FirebaseFirestore firestore})
//   - Method:      Future<bool> joinRaid({required String userId})
//   - Firestore doc: events/dragon_raid
//   - Fields:     slots_filled (int), max_slots (int)  ← snake_case
// @AETHER: Facade keeps test contract stable while internals stay clean-arch
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'data/datasources/raid_remote_source.dart';
import 'data/repositories/raid_repository_impl.dart';
import 'domain/usecases/join_raid_usecase.dart';
import 'domain/entities/raid_join_result.dart';

final class RaidService {
  RaidService({required FirebaseFirestore firestore})
      : _useCase = JoinRaidUseCase(
          RaidRepositoryImpl(
            RaidRemoteSource(firestore: firestore),
          ),
        );

  final JoinRaidUseCase _useCase;

  /// Returns true if the slot was successfully secured, false otherwise.
  // @AETHER: Returns bool (not sealed class) to satisfy the fixed test harness
  Future<bool> joinRaid({required String userId}) async {
    final RaidJoinResult result = await _useCase(playerId: userId);
    return switch (result) {
      RaidJoinSuccess() => true,
      RaidJoinFull() => false,
      RaidJoinAlreadyEnrolled() => false,
      RaidJoinError() => false,
    };
  }
}
