import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/common_widgets.dart';
import '../../../home/presentation/providers/match_controller.dart';

class ChatPage extends ConsumerWidget {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final joined = ref.watch(joinedMatchesProvider);

    if (joined.isEmpty) {
      return const SafeArea(
        child: EmptyState(
          icon: Icons.chat_bubble_outline,
          title: 'Sem chats ativos',
          description: 'Entre em um racha para liberar conversas da partida.',
        ),
      );
    }

    return DefaultTabController(
      length: joined.length,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppSectionHeader(
                title: 'Chat',
                subtitle: 'Conversa por racha (estilo rapido)',
              ),
              const SizedBox(height: 10),
              TabBar(
                isScrollable: true,
                tabs: [for (final match in joined) Tab(text: match.title)],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: TabBarView(
                  children: [for (final match in joined) _ChatRoom(matchTitle: match.title)],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatRoom extends StatefulWidget {
  const _ChatRoom({required this.matchTitle});

  final String matchTitle;

  @override
  State<_ChatRoom> createState() => _ChatRoomState();
}

class _ChatRoomState extends State<_ChatRoom> {
  final TextEditingController _controller = TextEditingController();
  final List<_Message> messages = <_Message>[
    const _Message(author: 'Sistema', text: 'Faltam 2 jogadores para fechar!'),
    const _Message(author: 'Joao', text: 'Chego 15 min antes.'),
    const _Message(author: 'Rafa', text: 'Alguem leva colete?'),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: messages.length,
            itemBuilder: (_, index) {
              final message = messages[index];
              final system = message.author == 'Sistema';
              return Align(
                alignment: system ? Alignment.center : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: system
                        ? Colors.orange.shade50
                        : Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${message.author}: ${message.text}',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              );
            },
          ),
        ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: 'Mensagem para ${widget.matchTitle}',
                ),
              ),
            ),
            IconButton.filled(
              onPressed: () {
                final text = _controller.text.trim();
                if (text.isEmpty) return;
                setState(() {
                  messages.add(_Message(author: 'Voce', text: text));
                });
                _controller.clear();
              },
              icon: const Icon(Icons.send),
            ),
          ],
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}

class _Message {
  const _Message({required this.author, required this.text});

  final String author;
  final String text;
}
