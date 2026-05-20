// lib/core/injection_container.dart
//
// Single source of truth for all dependencies.
// Uses flutter_riverpod Providers so widgets stay testable —
// override any provider in tests without touching production code.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/datasources/boss_remote_source.dart';
import '../data/datasources/chat_remote_source.dart';
import '../data/datasources/raid_remote_source.dart';
import '../data/repositories/boss_repository_impl.dart';
import '../data/repositories/chat_repository_impl.dart';
import '../data/repositories/raid_repository_impl.dart';
import '../domain/repositories/i_boss_repository.dart';
import '../domain/repositories/i_chat_repository.dart';
import '../domain/repositories/i_raid_repository.dart';
import '../domain/usecases/join_raid_usecase.dart';
import '../domain/usecases/watch_boss_usecase.dart';
import '../domain/usecases/watch_chat_usecase.dart';

// ── Firestore instance ───────────────────────────────────────────────────────
final Provider<FirebaseFirestore> firestoreProvider =
    Provider<FirebaseFirestore>(
  (_) => FirebaseFirestore.instance,
);

// ── Remote sources ───────────────────────────────────────────────────────────
final Provider<RaidRemoteSource> raidRemoteSourceProvider =
    Provider<RaidRemoteSource>(
  (Ref<RaidRemoteSource> ref) =>
      RaidRemoteSource(firestore: ref.read(firestoreProvider)),
);

final Provider<ChatRemoteSource> chatRemoteSourceProvider =
    Provider<ChatRemoteSource>(
  (Ref<ChatRemoteSource> ref) =>
      ChatRemoteSource(firestore: ref.read(firestoreProvider)),
);

final Provider<BossRemoteSource> bossRemoteSourceProvider =
    Provider<BossRemoteSource>(
  (Ref<BossRemoteSource> ref) =>
      BossRemoteSource(firestore: ref.read(firestoreProvider)),
);

// ── Repositories ─────────────────────────────────────────────────────────────
final Provider<IRaidRepository> raidRepositoryProvider =
    Provider<IRaidRepository>(
  (Ref<IRaidRepository> ref) =>
      RaidRepositoryImpl(ref.read(raidRemoteSourceProvider)),
);

final Provider<IChatRepository> chatRepositoryProvider =
    Provider<IChatRepository>(
  (Ref<IChatRepository> ref) =>
      ChatRepositoryImpl(ref.read(chatRemoteSourceProvider)),
);

final Provider<IBossRepository> bossRepositoryProvider =
    Provider<IBossRepository>(
  (Ref<IBossRepository> ref) =>
      BossRepositoryImpl(ref.read(bossRemoteSourceProvider)),
);

// ── Use cases ────────────────────────────────────────────────────────────────
final Provider<JoinRaidUseCase> joinRaidUseCaseProvider =
    Provider<JoinRaidUseCase>(
  (Ref<JoinRaidUseCase> ref) =>
      JoinRaidUseCase(ref.read(raidRepositoryProvider)),
);

final Provider<WatchChatUseCase> watchChatUseCaseProvider =
    Provider<WatchChatUseCase>(
  (Ref<WatchChatUseCase> ref) =>
      WatchChatUseCase(ref.read(chatRepositoryProvider)),
);

final Provider<WatchBossUseCase> watchBossUseCaseProvider =
    Provider<WatchBossUseCase>(
  (Ref<WatchBossUseCase> ref) =>
      WatchBossUseCase(ref.read(bossRepositoryProvider)),
);
