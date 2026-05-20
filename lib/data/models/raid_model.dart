import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ather/domain/entities/raid_slot.dart';

final class RaidModel {
  const RaidModel({
    required this.slotsFilled,
    required this.maxSlots,
    required this.players,
  });

  final int slotsFilled;
  final int maxSlots;
  final List<String> players;

  factory RaidModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final Map<String, dynamic> data = doc.data() ?? <String, dynamic>{};
    return RaidModel(
      // snake_case fields — dictated by test harness and RaidRemoteSource
      slotsFilled: (data['slots_filled'] as num? ?? 0).toInt(),
      maxSlots: (data['max_slots'] as num? ?? 15).toInt(),
      players: List<String>.from(
        (data['players'] as List<dynamic>? ?? <dynamic>[])
            .map((Object? e) => e.toString()),
      ),
    );
  }

  Map<String, Object> toMap() => <String, Object>{
        'slots_filled': slotsFilled,
        'max_slots': maxSlots,
        'players': players,
      };

  RaidSlot toEntity() => RaidSlot(
        slotsFilled: slotsFilled,
        maxSlots: maxSlots,
        players: players,
      );
}
