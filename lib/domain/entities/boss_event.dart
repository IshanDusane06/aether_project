/// lib/domain/entities/boss_event.dart
final class BossEvent {
  const BossEvent({
    required this.name,
    required this.spawnAt,
  });

  final String name;
  final DateTime spawnAt;

  Duration get timeRemaining {
    final Duration diff = spawnAt.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  bool get isActive => timeRemaining > Duration.zero;
}
