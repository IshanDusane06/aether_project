import 'package:ather/domain/entities/raid_join_result.dart';
import 'package:ather/domain/repositories/i_raid_repository.dart';

final class JoinRaidUseCase {
  const JoinRaidUseCase(this._repository);
  final IRaidRepository _repository;

  Future<RaidJoinResult> call({required String playerId}) =>
      _repository.joinRaid(playerId: playerId);
}
