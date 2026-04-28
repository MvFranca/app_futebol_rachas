import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/racha_models.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../providers/match_controller.dart';

class RachaDetailPage extends ConsumerWidget {
  const RachaDetailPage({super.key, required this.matchId});

  final String matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allMatches = ref.watch(matchControllerProvider).matches;
    final match = allMatches.firstWhere((m) => m.id == matchId);

    return Scaffold(
      appBar: AppBar(title: const Text('Detalhe do racha')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 220,
              child: Image.network(
                match.coverImageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: Colors.black12,
                  child: Icon(Icons.image_not_supported, size: 48),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            match.title,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            '${AppFormatters.dayHour(match.dateTime)} • ${match.locationName}',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              PillTag(label: match.type.label, icon: match.type.icon),
              PillTag(label: match.level.label, icon: Icons.speed),
              PillTag(
                label: '${match.slotsLeft} vagas restantes',
                icon: Icons.group_add,
              ),
              PillTag(
                label: AppFormatters.currency(match.price),
                icon: Icons.attach_money,
              ),
            ],
          ),
          const SizedBox(height: 18),
          const AppSectionHeader(title: 'Localizacao'),
          const SizedBox(height: 10),
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.map_outlined, size: 36),
                  SizedBox(height: 8),
                  Text('Mapa mockado para selecao do local'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const AppSectionHeader(title: 'Jogadores confirmados'),
          const SizedBox(height: 8),
          ...match.players.map(
            (player) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                child: Text(player.name.characters.first.toUpperCase()),
              ),
              title: Text(player.name),
              subtitle: Text(
                '${player.position} • Presenca ${(player.presenceRate * 100).toStringAsFixed(0)}%',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, size: 16, color: Colors.amber),
                  Text(player.rating.toStringAsFixed(1)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(match.description),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: PrimaryCtaButton(
          label: match.isFull ? 'Entrar na fila' : 'Entrar no racha',
          onPressed: () {
            ref.read(matchControllerProvider.notifier).join(match.id);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  match.isFull
                      ? 'Voce entrou na fila de espera.'
                      : 'Entrada confirmada com sucesso.',
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
