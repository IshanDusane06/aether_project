// lib/presentation/providers/raid_provider.dart
import 'package:ather/domain/usecases/join_raid_usecase.dart';
import 'package:ather/injection_container.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/raid_join_result.dart';
import '../../domain/entities/raid_slot.dart';

// ── Raid slot stream ────────────────────────────────────────────────────────
final StreamProvider<RaidSlot> raidSlotProvider =
    StreamProvider<RaidSlot>((Ref ref) {
  return ref.watch(raidRepositoryProvider).watchRaid();
});

// ── Join action state ───────────────────────────────────────────────────────
final AsyncNotifierProvider<RaidJoinNotifier, RaidJoinResult?>
    raidJoinProvider =
    AsyncNotifierProvider<RaidJoinNotifier, RaidJoinResult?>(() {
  return RaidJoinNotifier();
});

final class RaidJoinNotifier extends AsyncNotifier<RaidJoinResult?> {
  @override
  Future<RaidJoinResult?> build() async => null;

  Future<void> join({required String playerId}) async {
    state = const AsyncLoading<RaidJoinResult?>();
    final JoinRaidUseCase useCase = ref.read(joinRaidUseCaseProvider);
    final RaidJoinResult result = await useCase(playerId: playerId);
    state = AsyncData<RaidJoinResult?>(result);
  }
}
