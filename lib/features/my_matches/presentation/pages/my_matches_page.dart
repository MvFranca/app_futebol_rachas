import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/racha_models.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../home/presentation/pages/racha_detail_page.dart';
import '../../../home/presentation/providers/match_controller.dart';

class MyMatchesPage extends ConsumerStatefulWidget {
  const MyMatchesPage({super.key});

  @override
  ConsumerState<MyMatchesPage> createState() => _MyMatchesPageState();
}

class _MyMatchesPageState extends ConsumerState<MyMatchesPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final upcoming = ref.watch(joinedMatchesProvider);
    final past = ref.watch(pastMatchesProvider);
    final primary = Theme.of(context).colorScheme.primary;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppSectionHeader(
              title: 'Meus jogos',
              subtitle: 'Acompanhe status, chat e confirmacao',
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: _Metric(
                        label: 'Proximos',
                        value: '${upcoming.length}',
                        icon: Icons.schedule,
                        color: primary,
                      ),
                    ),
                    Expanded(
                      child: _Metric(
                        label: 'Concluidos',
                        value: '${past.length}',
                        icon: Icons.history_rounded,
                        color: Colors.blueGrey,
                      ),
                    ),
                    Expanded(
                      child: _Metric(
                        label: 'Presenca',
                        value: upcoming.isEmpty ? '--' : '88%',
                        icon: Icons.verified_user_outlined,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TabBar(
              controller: _tabController,
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              tabs: const [Tab(text: 'Proximos'), Tab(text: 'Passados')],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _MatchesList(matches: upcoming, isUpcoming: true),
                  _MatchesList(matches: past, isUpcoming: false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MatchesList extends ConsumerWidget {
  const _MatchesList({required this.matches, required this.isUpcoming});

  final List<RachaMatch> matches;
  final bool isUpcoming;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (matches.isEmpty) {
      return EmptyState(
        icon: isUpcoming ? Icons.event_busy : Icons.history,
        title: isUpcoming ? 'Nenhum jogo proximo' : 'Sem historico ainda',
        description: isUpcoming
            ? 'Entre em um racha na Home para aparecer aqui.'
            : 'Seus jogos finalizados vao aparecer aqui.',
      );
    }

    final controller = ref.read(matchControllerProvider.notifier);

    return ListView.builder(
      itemCount: matches.length,
      itemBuilder: (context, index) {
        final match = matches[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => RachaDetailPage(matchId: match.id),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          match.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      _StatusPill(status: match.status),
                      if (isUpcoming)
                        PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'cancelar') {
                              controller.cancelPresence(match.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Presenca cancelada.')),
                              );
                            } else if (value == 'chat') {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Abra a aba Chat para conversar.'),
                                ),
                              );
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'chat', child: Text('Abrir chat')),
                            PopupMenuItem(
                              value: 'cancelar',
                              child: Text('Cancelar presenca'),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _InfoRow(
                    icon: Icons.calendar_today_outlined,
                    text: AppFormatters.dayHour(match.dateTime),
                  ),
                  const SizedBox(height: 6),
                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    text: match.locationName,
                  ),
                  const SizedBox(height: 6),
                  _InfoRow(
                    icon: Icons.groups_2_outlined,
                    text: '${match.slotsTaken}/${match.totalSlots} jogadores',
                  ),
                  if (isUpcoming) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Abra a aba Chat para conversar.'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.chat_bubble_outline, size: 18),
                            label: const Text('Chat'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () {
                              controller.cancelPresence(match.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Presenca cancelada.')),
                              );
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                            label: const Text('Cancelar'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final MatchStatus status;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          status.label,
          style: TextStyle(
            color: status.color,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.black54),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.black87),
          ),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(icon, size: 17, color: color),
        ),
        const SizedBox(height: 5),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
      ],
    );
  }
}
