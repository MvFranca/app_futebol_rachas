import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/racha_models.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../providers/match_controller.dart';
import '../widgets/racha_list_tile.dart';
import '../widgets/racha_swipe_card.dart';
import 'racha_detail_page.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(matchControllerProvider);
    final matches = ref.watch(discoverMatchesProvider);
    final notifications = ref.watch(notificationProvider);
    final controller = ref.read(matchControllerProvider.notifier);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: Column(
          children: [
            _HeaderBanner(
              state: state,
              onToggleMode: controller.toggleMode,
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemBuilder: (_, index) => _SignalChip(text: notifications[index]),
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemCount: notifications.length,
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: matches.isEmpty
                    ? const EmptyState(
                        icon: Icons.check_circle_outline,
                        title: 'Sem rachas no radar',
                        description:
                            'Voce ja viu todos os jogos. Volte mais tarde para novas partidas.',
                      )
                    : state.viewMode == HomeViewMode.swipe
                    ? _SwipeMode(matches: matches)
                    : _ListMode(matches: matches),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwipeMode extends ConsumerWidget {
  const _SwipeMode({required this.matches});

  final List<RachaMatch> matches;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final top = matches.first;
    final controller = ref.read(matchControllerProvider.notifier);

    return Column(
      children: [
        Expanded(
          child: Dismissible(
            key: ValueKey(top.id),
            onDismissed: (direction) {
              if (direction == DismissDirection.endToStart) {
                controller.ignore(top.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Racha ignorado.'),
                    action: SnackBarAction(
                      label: 'Desfazer',
                      onPressed: () => controller.undoIgnore(top.id),
                    ),
                  ),
                );
              } else {
                HapticFeedback.mediumImpact();
                controller.join(top.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Voce entrou no racha!')),
                );
              }
            },
            background: _SwipeBg(
              color: Colors.green.shade400,
              icon: Icons.check_circle,
              label: 'Entrar',
              alignment: Alignment.centerLeft,
            ),
            secondaryBackground: _SwipeBg(
              color: Colors.grey.shade500,
              icon: Icons.close,
              label: 'Ignorar',
              alignment: Alignment.centerRight,
            ),
            child: RachaSwipeCard(
              match: top,
              onFavorite: () => controller.favorite(top.id),
              onOpenDetails: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => RachaDetailPage(matchId: top.id),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  controller.ignore(top.id);
                },
                icon: const Icon(Icons.close_rounded),
                label: const Text('Ignorar'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  controller.join(top.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Voce entrou no racha!')),
                  );
                },
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Entrar'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _ListMode extends ConsumerWidget {
  const _ListMode({required this.matches});

  final List<RachaMatch> matches;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(matchControllerProvider.notifier);
    return ListView.builder(
      itemCount: matches.length,
      itemBuilder: (context, index) {
        final match = matches[index];
        return RachaListTile(
          match: match,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => RachaDetailPage(matchId: match.id),
              ),
            );
          },
          onFavorite: () => controller.favorite(match.id),
          onQuickJoin: () {
            HapticFeedback.lightImpact();
            controller.join(match.id);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Entrada confirmada em ${match.title}.')),
            );
          },
        );
      },
    );
  }
}

class _SwipeBg extends StatelessWidget {
  const _SwipeBg({
    required this.color,
    required this.icon,
    required this.label,
    required this.alignment,
  });

  final Color color;
  final IconData icon;
  final String label;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
      ),
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}

class _HeaderBanner extends StatelessWidget {
  const _HeaderBanner({required this.state, required this.onToggleMode});

  final MatchState state;
  final VoidCallback onToggleMode;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black12),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        child: Row(
          children: [
            const Expanded(
              child: AppSectionHeader(
                title: '<logo do app>',
              ),
            ),
            IconButton(
              tooltip: 'Alternar modo',
              style: IconButton.styleFrom(
                backgroundColor: primary.withValues(alpha: 0.1),
                foregroundColor: primary,
              ),
              onPressed: onToggleMode,
              icon: Icon(
                state.viewMode == HomeViewMode.swipe
                    ? Icons.view_list_rounded
                    : Icons.swipe_rounded,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignalChip extends StatelessWidget {
  const _SignalChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: primary.withValues(alpha: 0.16)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.notifications_active_outlined, size: 15, color: primary),
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 245),
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

