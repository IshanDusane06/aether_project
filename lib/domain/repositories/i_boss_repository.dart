import 'package:ather/domain/entities/boss_event.dart';

abstract interface class IBossRepository {
  Stream<BossEvent> watchBossEvent();
}
