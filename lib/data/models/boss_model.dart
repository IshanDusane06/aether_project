import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ather/domain/entities/boss_event.dart';

final class BossModel {
  const BossModel({required this.name, required this.spawnAt});

  factory BossModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final Map<String, dynamic> data = doc.data() ?? <String, dynamic>{};
    return BossModel(
      name: data['name'] as String? ?? 'World Boss',
      spawnAt: (data['spawnAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  final String name;
  final DateTime spawnAt;

  BossEvent toEntity() => BossEvent(name: name, spawnAt: spawnAt);
}
