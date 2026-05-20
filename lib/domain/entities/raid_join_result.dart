/// lib/domain/entities/raid_join_result.dart
///
/// Pure domain result — no Firebase imports here.
sealed class RaidJoinResult {
  const RaidJoinResult();
}

final class RaidJoinSuccess extends RaidJoinResult {
  const RaidJoinSuccess({required this.slotNumber});
  final int slotNumber;
}

final class RaidJoinFull extends RaidJoinResult {
  const RaidJoinFull();
}

final class RaidJoinAlreadyEnrolled extends RaidJoinResult {
  const RaidJoinAlreadyEnrolled();
}

final class RaidJoinError extends RaidJoinResult {
  const RaidJoinError({required this.message});
  final String message;
}
