import 'package:ather/domain/entities/raid_join_result.dart';
import 'package:ather/domain/entities/raid_slot.dart';
import 'package:ather/domain/repositories/i_raid_repository.dart';
import 'package:ather/data/datasources/raid_remote_source.dart';
import '../models/raid_model.dart';

final class RaidRepositoryImpl implements IRaidRepository {
  const RaidRepositoryImpl(this._source);
  final RaidRemoteSource _source;

  @override
  Future<RaidJoinResult> joinRaid({required String playerId}) =>
      _source.joinRaid(playerId: playerId);

  @override
  Stream<RaidSlot> watchRaid() =>
      _source.watchRaid().map((RaidModel model) => model.toEntity());

  @override
  Future<void> resetRaid() => _source.resetRaid();
}
