# Project Aether

A single-screen Flutter MMORPG "World Event" app with a live boss countdown, atomic raid slot reservation, and real-time sharded chat.

---

## Firebase Cost Strategy

> **"If 10,000 players are chatting in the engagement box at once, how would you structure the Firebase queries to avoid a massive 'Read' cost bill?"**

Instead of a single unbounded collection that fans a live `snapshots()` listener out to every one of the 10,000 connected clients — which charges one read per document per connected client on every write — the chat collection is split into **regional or server-assigned shards** (e.g. `chats/{shardId}/messages`), so each listener only subscribes to the ~200–500 players assigned to its shard, reducing read fan-out by 20–50×. Each shard listener uses `.orderBy('sentAt', descending: true).limit(50)` so Firestore only evaluates the 50 newest documents instead of scanning the entire collection history, keeping per-query read counts bounded regardless of how many messages accumulate. Finally, messages older than a configurable window (e.g. 5 minutes) are purged by a Cloud Function on a scheduled trigger, keeping each shard's document count small so new listeners never pay a cold-read tax to catch up on stale history.

---

## Architecture

```
lib/
├── raid_service.dart                  ← Public facade (required by test harness)
│
├── core/
│   ├── constants.dart                 ← AppConstants
│   └── injection_container.dart       ← All Riverpod providers
│
├── domain/                            ← Pure Dart. Zero Firebase/Flutter imports.
│   ├── entities/
│   │   ├── boss_event.dart
│   │   ├── chat_message.dart
│   │   ├── raid_join_result.dart      ← sealed class
│   │   └── raid_slot.dart
│   ├── repositories/                  ← abstract interface classes
│   │   ├── i_boss_repository.dart
│   │   ├── i_chat_repository.dart
│   │   └── i_raid_repository.dart
│   └── usecases/
│       ├── join_raid_usecase.dart
│       ├── watch_boss_usecase.dart
│       └── watch_chat_usecase.dart
│
├── data/                              ← Firebase lives ONLY here.
│   ├── datasources/
│   │   ├── boss_remote_source.dart
│   │   ├── chat_remote_source.dart
│   │   └── raid_remote_source.dart    ← Firestore runTransaction logic
│   ├── models/
│   │   ├── boss_model.dart
│   │   ├── chat_model.dart
│   │   └── raid_model.dart
│   └── repositories/
│       ├── boss_repository_impl.dart
│       ├── chat_repository_impl.dart
│       └── raid_repository_impl.dart
│
└── presentation/
    ├── providers/
    │   ├── boss_timer_provider.dart
    │   ├── chat_provider.dart
    │   └── raid_provider.dart
    ├── screens/
    │   └── world_event_screen.dart
    └── widgets/
        ├── boss_timer_widget.dart     ← 100ms Timer.periodic
        ├── chat_box_widget.dart
        └── raid_button_widget.dart

test/
└── raid_concurrency_test.dart         ← Provided harness (unmodified)
```

### Clean Architecture Rules Enforced

| Rule                                     | How                                                                                                              |
| ---------------------------------------- | ---------------------------------------------------------------------------------------------------------------- |
| Domain has zero framework imports        | No `cloud_firestore` or `flutter` in `domain/`                                                                   |
| Firebase confined to `data/datasources/` | All other layers talk to abstract interfaces                                                                     |
| Test contract never broken               | `lib/raid_service.dart` is a thin facade that maps the sealed-class domain result to the `bool` the test expects |

### Concurrency: Why `runTransaction`?

Firestore transactions are **serialised server-side per document**. When 50 clients hit Join at the same millisecond, Firestore queues them and processes each one atomically against the `events/dragon_raid` document. No two transactions ever read the same `slots_filled` value simultaneously, so the 16th request always sees `slots_filled == 15` and gets `false`. A plain `get()` + `update()` cannot provide this guarantee.

---

## Setup

```bash
# 1. Run the provided setup script (installs fake_cloud_firestore, sets up git hook)
dart setup.dart

# 2. Get dependencies
flutter pub get

# 3. Run the concurrency test
flutter test test/raid_concurrency_test.dart

# 4. Run the full linter + test suite and generate ARCHITECTURE_REPORT.md
dart aether_linter.dart
```

---

## Firestore Schema

| Collection | Document      | Fields                                                              |
| ---------- | ------------- | ------------------------------------------------------------------- |
| `events`   | `dragon_raid` | `slots_filled` (int), `max_slots` (int), `players` (List\<String\>) |
| `events`   | `world_boss`  | `name` (String), `spawnAt` (Timestamp)                              |
| `chats`    | `{shardId}`   | sub-collection: `messages/{id}` → `playerId`, `text`, `sentAt`      |
