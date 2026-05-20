import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ather/data/models/boss_model.dart';

final class BossRemoteSource {
  BossRemoteSource({required FirebaseFirestore firestore})
      : _firestore = firestore;

  final FirebaseFirestore _firestore;

  Stream<BossModel> watchBossEvent() => _firestore
      .collection('events')
      .doc('world_boss')
      .snapshots()
      .map(BossModel.fromFirestore);
}
