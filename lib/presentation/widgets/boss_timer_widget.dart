import 'dart:async';
import 'package:ather/domain/entities/boss_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/boss_timer_provider.dart';

class BossTimerWidget extends ConsumerStatefulWidget {
  const BossTimerWidget({super.key});

  @override
  ConsumerState<BossTimerWidget> createState() => _BossTimerWidgetState();
}

class _BossTimerWidgetState extends ConsumerState<BossTimerWidget> {
  late final Timer _ticker;
  // Local tick drives the 100ms rebuild; Firestore stream drives spawnAt.
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    // 100ms ticker — pure local timer, no extra Firestore reads.
    _ticker = Timer.periodic(
      const Duration(milliseconds: 100),
      (_) => _refresh(),
    );
  }

  void _refresh() {
    final AsyncValue<BossEvent> bossAsync = ref.read(bossEventProvider);
    final BossEvent? boss = bossAsync.valueOrNull;
    if (boss == null) return;
    setState(() => _remaining = boss.timeRemaining);
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  String _format(Duration d) {
    final String h = d.inHours.toString().padLeft(2, '0');
    final String m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final String s = (d.inSeconds % 60).toString().padLeft(2, '0');
    final String ms = (d.inMilliseconds % 1000 ~/ 100).toString();
    return '$h:$m:$s.$ms';
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<BossEvent> bossAsync = ref.watch(bossEventProvider);

    return bossAsync.when(
      loading: () => const CircularProgressIndicator.adaptive(),
      error: (Object e, _) => Text('Error: $e'),
      data: (BossEvent boss) => Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            boss.name,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            _format(_remaining),
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              color: _remaining == Duration.zero ? Colors.red : null,
            ),
          ),
          if (!boss.isActive)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('⚠ Boss has spawned!'),
            ),
        ],
      ),
    );
  }
}
