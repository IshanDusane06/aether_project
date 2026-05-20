// lib/presentation/widgets/chat_box_widget.dart
import 'package:ather/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/i_chat_repository.dart';
import '../providers/chat_provider.dart';

class ChatBoxWidget extends ConsumerStatefulWidget {
  const ChatBoxWidget({super.key, required this.shardId});
  final String shardId;

  @override
  ConsumerState<ChatBoxWidget> createState() => _ChatBoxWidgetState();
}

class _ChatBoxWidgetState extends ConsumerState<ChatBoxWidget> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final String text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();

    final IChatRepository repo = ref.read(chatRepositoryProvider);
    await repo.sendMessage(
      shardId: widget.shardId,
      message: ChatMessage(
        id: '',
        playerId: AppConstants.currentPlayerId,
        text: text,
        sentAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<ChatMessage>> messagesAsync =
        ref.watch(chatMessagesProvider(widget.shardId));

    return Column(
      children: <Widget>[
        Expanded(
          child: messagesAsync.when(
            loading: () =>
                const Center(child: CircularProgressIndicator.adaptive()),
            error: (Object error, StackTrace? stackTrace) =>
                Center(child: Text('Error: $error')),
            data: (List<ChatMessage> messages) => ListView.builder(
              controller: _scroll,
              reverse: true,
              itemCount: messages.length,
              itemBuilder: (BuildContext _, int i) {
                final ChatMessage msg = messages[i];
                return ListTile(
                  dense: true,
                  leading: CircleAvatar(
                    radius: 14,
                    child: Text(
                      msg.playerId.substring(0, 1).toUpperCase(),
                    ),
                  ),
                  title: Text(msg.text),
                  subtitle: Text(
                    msg.playerId,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                );
              },
            ),
          ),
        ),
        SafeArea(
          top: false,
          left: false,
          right: false,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 20, left: 16, right: 16),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Say something…',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (String _) => _send(),
                    textInputAction: TextInputAction.send,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _send,
                  icon: const Icon(Icons.send),
                  tooltip: 'Send',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
