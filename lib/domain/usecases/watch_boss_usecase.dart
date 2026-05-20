import 'package:ather/domain/entities/boss_event.dart';
import 'package:ather/domain/repositories/i_boss_repository.dart';

final class WatchBossUseCase {
  const WatchBossUseCase(this._repository);
  final IBossRepository _repository;

  Stream<BossEvent> call() => _repository.watchBossEvent();
}
