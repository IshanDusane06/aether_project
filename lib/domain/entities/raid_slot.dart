/// lib/domain/entities/raid_slot.dart
final class RaidSlot {
  const RaidSlot({
    required this.slotsFilled,
    required this.maxSlots,
    required this.players,
  });

  final int slotsFilled;
  final int maxSlots;
  final List<String> players;

  bool get isFull => slotsFilled >= maxSlots;
  int get slotsRemaining => (maxSlots - slotsFilled).clamp(0, maxSlots);
}
