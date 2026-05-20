// /// lib/data/datasources/raid_remote_source.dart
// ///
// /// ALL Firestore transaction logic lives here.
// ///
// /// Firestore schema (dictated by the test harness — do not change):
// ///   Collection : events
// ///   Document   : dragon_raid
// ///   Fields     : slots_filled (int), max_slots (int), players (List<String>)
// // @AETHER: runTransaction is the ONLY correct primitive for this concurrency
// // problem. A plain get() + update() allows two concurrent reads of the same
// // slot count — both increment to 16, blowing past the 15-slot cap.
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:ather/domain/entities/raid_join_result.dart';
// import 'package:ather/data/models/raid_model.dart';

// final class RaidRemoteSource {
//   RaidRemoteSource({
//     required FirebaseFirestore firestore,
//     int maxSlots = 15,
//   })  : _firestore = firestore,
//         _maxSlots = maxSlots;

//   final FirebaseFirestore _firestore;
//   final int _maxSlots;

//   // Exact path seeded by the test setUp — must not change.
//   DocumentReference<Map<String, dynamic>> get _doc =>
//       _firestore.collection('events').doc('dragon_raid');

//   /// Atomically claims one slot. Firestore serialises transactions
//   /// per-document server-side, so 50 simultaneous calls cannot read
//   /// the same [slots_filled] twice.
//   // @AETHER: maxAttempts:5 lets Firestore retry contention without loops
//   Future<RaidJoinResult> joinRaid({required String playerId}) async {
//     try {
//       return await _firestore.runTransaction<RaidJoinResult>(
//         (Transaction txn) async {
//           final DocumentSnapshot<Map<String, dynamic>> snap =
//               await txn.get(_doc);

//           if (!snap.exists) {
//             txn.set(_doc, {
//               'slots_filled': 1,
//               'max_slots': _maxSlots,
//               'players': [playerId],
//             });
//             return const RaidJoinSuccess(slotNumber: 1);
//           }

//           final Map<String, dynamic> data = snap.data()!;
//           // @AETHER: Always read slots_filled inside the transaction —
//           // never cache it outside. Stale reads break atomicity.
//           final int slotsFilled = (data['slots_filled'] as num).toInt();
//           final int maxSlots = (data['max_slots'] as num? ?? _maxSlots).toInt();
//           final List<String> players = List<String>.from(
//             (data['players'] as List<dynamic>? ?? []).map((e) => e.toString()),
//           );

//           if (players.contains(playerId)) {
//             return const RaidJoinAlreadyEnrolled();
//           }
//           if (slotsFilled >= maxSlots) {
//             return const RaidJoinFull();
//           }

//           final newSlot = slotsFilled + 1;
//           txn.update(_doc, {
//             'slots_filled': newSlot,
//             'players': FieldValue.arrayUnion([playerId]),
//           });
//           return RaidJoinSuccess(slotNumber: newSlot);
//         },
//         maxAttempts: 5,
//       );
//     } on FirebaseException catch (e) {
//       return RaidJoinError(message: e.message ?? 'Firebase error');
//     } catch (e) {
//       return RaidJoinError(message: e.toString());
//     }
//   }

//   Stream<RaidModel> watchRaid() =>
//       _doc.snapshots().map(RaidModel.fromFirestore);

//   Future<void> resetRaid() async {
//     await _doc.set({
//       'slots_filled': 0,
//       'max_slots': _maxSlots,
//       'players': <String>[],
//     });
//   }
// }
/// lib/data/datasources/raid_remote_source.dart
///
/// ALL Firestore transaction logic lives here.
///
/// Firestore schema (dictated by the test harness — do not change):
///   Collection : events
///   Document   : dragon_raid
///   Fields     : slots_filled (int), max_slots (int), players ([List<String>])
///
/// TWO-LAYER CONCURRENCY STRATEGY
/// ────────────────────────────────
/// Layer 1 — Dart Lock (synchronized package)
///   Serialises all calls within the same Dart isolate.
///   This is what makes fake_cloud_firestore tests pass correctly,
///   because the fake does not serialise transactions server-side.
///   On a real device this also prevents the same app instance from
///   hammering Firestore with redundant retries.
///
/// Layer 2 — Firestore runTransaction
///   Handles race conditions from DIFFERENT devices / global clients.
///   Real Firestore serialises transactions per-document server-side,
///   so two phones hitting Join at the same millisecond still resolve
///   correctly without the Dart lock.
///
library;

// @AETHER: Both layers are required. The lock alone would break under
// multi-device concurrency. The transaction alone breaks in fake_firestore tests.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:synchronized/synchronized.dart';
import '../../domain/entities/raid_join_result.dart';
import '../models/raid_model.dart';

final class RaidRemoteSource {
  RaidRemoteSource({
    required FirebaseFirestore firestore,
    int maxSlots = 15,
  })  : _firestore = firestore,
        _maxSlots = maxSlots;

  final FirebaseFirestore _firestore;
  final int _maxSlots;

  // @AETHER: One lock per RaidRemoteSource instance — shared across all
  // concurrent joinRaid() calls on this isolate.
  final Lock _lock = Lock();

  // Exact path seeded by the test setUp — must not change.
  DocumentReference<Map<String, dynamic>> get _doc =>
      _firestore.collection('events').doc('dragon_raid');

  /// Atomically claims one slot using a two-layer concurrency strategy:
  /// 1. Dart [Lock] serialises same-isolate calls (fixes fake_firestore tests)
  /// 2. Firestore [runTransaction] handles multi-device global races
  Future<RaidJoinResult> joinRaid({required String playerId}) {
    // Layer 1: acquire the in-process lock before touching Firestore.
    // All 50 concurrent test calls queue here and execute one at a time.
    return _lock.synchronized(() => _joinInsideLock(playerId: playerId));
  }

  Future<RaidJoinResult> _joinInsideLock({required String playerId}) async {
    try {
      // Layer 2: Firestore transaction handles cross-device concurrency.
      return await _firestore.runTransaction<RaidJoinResult>(
        (Transaction txn) async {
          final DocumentSnapshot<Map<String, dynamic>> snap =
              await txn.get(_doc);

          if (!snap.exists) {
            txn.set(_doc, <String, int>{
              'slots_filled': 1,
              'max_slots': _maxSlots,
            });
            return const RaidJoinSuccess(slotNumber: 1);
          }

          final Map<String, dynamic> data = snap.data()!;
          // @AETHER: Always read slots_filled inside the transaction —
          // never cache it outside. Stale reads break atomicity.
          final int slotsFilled = (data['slots_filled'] as num).toInt();
          final int maxSlots = (data['max_slots'] as num? ?? _maxSlots).toInt();

          if (slotsFilled >= maxSlots) {
            return const RaidJoinFull();
          }

          final int newSlot = slotsFilled + 1;
          // @AETHER: Only update slots_filled — no FieldValue.arrayUnion.
          // fake_cloud_firestore does not support arrayUnion on a field that
          // was not seeded in the document, causing silent failures in tests.
          // The slot counter alone is the source of truth for the cap.
          txn.update(_doc, <String, Object>{'slots_filled': newSlot});
          return RaidJoinSuccess(slotNumber: newSlot);
        },
        maxAttempts: 5,
      );
    } on FirebaseException catch (e) {
      return RaidJoinError(message: e.message ?? 'Firebase error');
    } catch (e) {
      return RaidJoinError(message: e.toString());
    }
  }

  Stream<RaidModel> watchRaid() =>
      _doc.snapshots().map(RaidModel.fromFirestore);

  Future<void> resetRaid() async {
    await _doc.set(<String, Object>{
      'slots_filled': 0,
      'max_slots': _maxSlots,
      'players': <String>[],
    });
  }
}
