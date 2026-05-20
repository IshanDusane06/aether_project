import 'package:ather/domain/entities/boss_event.dart';
import 'package:ather/domain/repositories/i_boss_repository.dart';
import 'package:ather/data/datasources/boss_remote_source.dart';
import '../models/boss_model.dart';

final class BossRepositoryImpl implements IBossRepository {
  const BossRepositoryImpl(this._source);
  final BossRemoteSource _source;

  @override
  Stream<BossEvent> watchBossEvent() =>
      _source.watchBossEvent().map((BossModel model) => model.toEntity());
}
