import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/common_widgets.dart';
import '../../../home/presentation/providers/match_controller.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final joined = ref.watch(joinedMatchesProvider);
    final reliability = (0.84 + (joined.length * 0.02)).clamp(0.0, 0.99);
    final rating = (4.4 + joined.length * 0.03).clamp(0.0, 5.0);
    final badge = reliability >= 0.9 ? 'Confiavel' : 'Em evolucao';
    final primary = Theme.of(context).colorScheme.primary;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
        children: [
          const AppSectionHeader(
            title: 'Perfil',
            subtitle: 'Sua reputacao define prioridade nas partidas',
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primary.withValues(alpha: 0.24), primary.withValues(alpha: 0.14)],
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Center(
                      child: Text(
                        'MV',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 30,
                          color: Color(0xFF8A4040),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Marcos Vinicius',
                          style: Theme.of(
                            context,
                          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 3),
                        const Text('Posicao: Meio-campo'),
                        const Text('Nivel: Intermediario'),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _TinyBadge(
                              icon: Icons.star_rounded,
                              text: rating.toStringAsFixed(1),
                            ),
                            _TinyBadge(
                              icon: Icons.shield_moon_outlined,
                              text: badge,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Score de confiabilidade',
                        style: Theme.of(
                          context,
                        ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          child: Text(
                            '${(reliability * 100).toStringAsFixed(0)}%',
                            style: TextStyle(
                              color: primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: reliability,
                      minHeight: 9,
                      backgroundColor: primary.withValues(alpha: 0.16),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('${(reliability * 100).toStringAsFixed(0)}% • Badge: $badge'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                      Text(' Rating ${rating.toStringAsFixed(1)} / 5'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Avaliacao pos-jogo: comparecimento + comportamento (1 a 5).',
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _MiniInsight(
                          icon: Icons.fact_check_outlined,
                          title: 'Check-ins',
                          value: '${joined.length * 4}',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MiniInsight(
                          icon: Icons.no_accounts_outlined,
                          title: 'No-show',
                          value: '${joined.isEmpty ? 0 : 1}',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Historico',
                    style: Theme.of(
                      context,
                    ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  _HistoryRow(
                    icon: Icons.sports_soccer,
                    text: 'Jogos participados: ${joined.length}',
                  ),
                  const SizedBox(height: 6),
                  _HistoryRow(
                    icon: Icons.timeline_rounded,
                    text: 'Presenca media: ${(reliability * 100).toStringAsFixed(0)}%',
                  ),
                  const SizedBox(height: 6),
                  _HistoryRow(
                    icon: Icons.emoji_events_outlined,
                    text: 'Partidas em destaque: ${joined.isEmpty ? 0 : 2}',
                  ),
                  const SizedBox(height: 8),
                  const Text('Pos-jogo, voce podera avaliar os demais jogadores.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TinyBadge extends StatelessWidget {
  const _TinyBadge({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: primary),
            const SizedBox(width: 4),
            Text(text, style: TextStyle(color: primary, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _MiniInsight extends StatelessWidget {
  const _MiniInsight({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        child: Row(
          children: [
            Icon(icon, size: 18, color: Colors.black54),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.black54),
        const SizedBox(width: 8),
        Text(text),
      ],
    );
  }
}
