import 'package:ather/injection_container.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ather/domain/entities/boss_event.dart';

final StreamProvider<BossEvent> bossEventProvider =
    StreamProvider<BossEvent>((Ref ref) {
  return ref.watch(bossRepositoryProvider).watchBossEvent();
});
