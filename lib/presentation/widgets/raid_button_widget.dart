import 'package:ather/domain/entities/raid_slot.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ather/core/constants.dart';
import 'package:ather/domain/entities/raid_join_result.dart';
import 'package:ather/presentation/providers/raid_provider.dart';

class RaidButtonWidget extends ConsumerWidget {
  const RaidButtonWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<RaidSlot> slotAsync = ref.watch(raidSlotProvider);
    final AsyncValue<RaidJoinResult?> joinAsync = ref.watch(raidJoinProvider);

    // Show snackbar when join result arrives.
    ref.listen(raidJoinProvider, (_, AsyncValue<RaidJoinResult?> next) {
      final RaidJoinResult? result = next.valueOrNull;
      if (result == null) return;
      final String msg = switch (result) {
        RaidJoinSuccess(:final int slotNumber) => '✅ Slot $slotNumber secured!',
        RaidJoinFull() => '❌ Raid is full.',
        RaidJoinAlreadyEnrolled() => 'You are already in the raid.',
        RaidJoinError(:final String message) => 'Error: $message',
      };
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(msg)));
    });

    return slotAsync.when(
      loading: () => const CircularProgressIndicator.adaptive(),
      error: (Object e, _) => Text('Error: $e'),
      data: (RaidSlot slot) {
        final bool isLoading = joinAsync.isLoading;
        final bool isFull = slot.isFull;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text('Geo-Raid  ${slot.slotsFilled} / ${slot.maxSlots} slots'),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: (isFull || isLoading)
                  ? null
                  : () => ref
                      .read(raidJoinProvider.notifier)
                      .join(playerId: AppConstants.currentPlayerId),
              child: isLoading
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(isFull ? 'Raid Full' : 'Join Raid'),
            ),
          ],
        );
      },
    );
  }
}
