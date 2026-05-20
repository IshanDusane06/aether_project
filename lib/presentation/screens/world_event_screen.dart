// lib/presentation/screens/world_event_screen.dart
import 'package:flutter/material.dart';
import '../widgets/boss_timer_widget.dart';
import '../widgets/raid_button_widget.dart';
import '../widgets/chat_box_widget.dart';
import '../../core/constants.dart';

class WorldEventScreen extends StatelessWidget {
  const WorldEventScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Project Aether')),
      body: const Column(
        children: <Widget>[
          // ── 1. Global Pulse ───────────────────────────────────────────
          Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: BossTimerWidget(),
          ),
          Divider(),
          // ── 2. Geo-Raid ───────────────────────────────────────────────
          Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: RaidButtonWidget(),
          ),
          Divider(),
          // ── 3. Engagement Chat ────────────────────────────────────────
          Expanded(
            child: ChatBoxWidget(shardId: AppConstants.defaultChatShard),
          ),
        ],
      ),
    );
  }
}
