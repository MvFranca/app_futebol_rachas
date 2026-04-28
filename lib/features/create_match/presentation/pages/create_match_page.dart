import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/racha_models.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../home/presentation/providers/match_controller.dart';

class CreateMatchPage extends ConsumerStatefulWidget {
  const CreateMatchPage({super.key});

  @override
  ConsumerState<CreateMatchPage> createState() => _CreateMatchPageState();
}

class _CreateMatchPageState extends ConsumerState<CreateMatchPage> {
  int step = 0;
  DateTime selectedDate = DateTime.now().add(const Duration(days: 1, hours: 2));
  TimeOfDay selectedTime = const TimeOfDay(hour: 20, minute: 0);
  MatchType selectedType = MatchType.society;
  SkillLevel selectedLevel = SkillLevel.intermediario;
  String locationName = 'Arena Central';
  double price = 20;
  int totalPlayers = 10;

  @override
  Widget build(BuildContext context) {
    final steps = <String>[
      'Data e hora',
      'Tipo e nivel',
      'Localizacao',
      'Valor e jogadores',
      'Revisao',
    ];
    final progress = (step + 1) / steps.length;
    final primary = Theme.of(context).colorScheme.primary;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppSectionHeader(
              title: 'Criar racha',
              subtitle: 'Fluxo rapido em 5 passos',
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: primary.withValues(alpha: 0.16),
              ),
            ),
            const SizedBox(height: 10),
            DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: primary.withValues(alpha: 0.12)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Icon(Icons.flag_circle_outlined, size: 16, color: primary),
                    const SizedBox(width: 8),
                    Text(
                      'Etapa ${step + 1}: ${steps[step]}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Expanded(child: _buildStepContent()),
            Row(
              children: [
                if (step > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() => step--),
                      child: const Text('Voltar'),
                    ),
                  ),
                if (step > 0) const SizedBox(width: 10),
                Expanded(
                  child: PrimaryCtaButton(
                    label: step == 4 ? 'Criar agora' : 'Continuar',
                    onPressed: () {
                      if (step < 4) {
                        setState(() => step++);
                        return;
                      }
                      _createMatch();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (step) {
      case 0:
        return _DateTimeStep(
          selectedDate: selectedDate,
          selectedTime: selectedTime,
          onDate: (date) => setState(() => selectedDate = date),
          onTime: (time) => setState(() => selectedTime = time),
        );
      case 1:
        return _TypeLevelStep(
          type: selectedType,
          level: selectedLevel,
          onType: (value) => setState(() => selectedType = value),
          onLevel: (value) => setState(() => selectedLevel = value),
        );
      case 2:
        return _LocationStep(
          locationName: locationName,
          onChanged: (value) => setState(() => locationName = value),
        );
      case 3:
        return _PriceStep(
          price: price,
          totalPlayers: totalPlayers,
          onPrice: (value) => setState(() => price = value),
          onPlayers: (value) => setState(() => totalPlayers = value),
        );
      default:
        return _ReviewStep(
          dateTime: _selectedDateTime(),
          selectedType: selectedType,
          selectedLevel: selectedLevel,
          locationName: locationName,
          price: price,
          totalPlayers: totalPlayers,
        );
    }
  }

  DateTime _selectedDateTime() {
    return DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );
  }

  void _createMatch() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final newMatch = RachaMatch(
      id: 'custom_$now',
      title: 'Racha ${selectedType.label} ${selectedTime.format(context)}',
      dateTime: _selectedDateTime(),
      distanceKm: 2.0,
      type: selectedType,
      level: selectedLevel,
      price: price,
      slotsTaken: 1,
      totalSlots: totalPlayers,
      locationName: locationName,
      coverImageUrl:
          'https://images.unsplash.com/photo-1517466787929-bc90951d0974',
      players: const [
        Player(
          id: 'owner',
          name: 'Voce',
          position: 'Organizador',
          rating: 5,
          presenceRate: 1,
        ),
      ],
      status: MatchStatus.confirmado,
      description: 'Partida criada com fluxo rapido do RachaMatch.',
    );

    ref.read(matchControllerProvider.notifier).createMatch(newMatch);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Racha criado e voce ja entrou no jogo.')),
      );
      setState(() => step = 0);
    }
  }
}

class _DateTimeStep extends StatelessWidget {
  const _DateTimeStep({
    required this.selectedDate,
    required this.selectedTime,
    required this.onDate,
    required this.onTime,
  });

  final DateTime selectedDate;
  final TimeOfDay selectedTime;
  final ValueChanged<DateTime> onDate;
  final ValueChanged<TimeOfDay> onTime;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Data'),
              subtitle: Text(AppFormatters.dayHour(selectedDate)),
              trailing: IconButton(
                icon: const Icon(Icons.calendar_today),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 120)),
                    initialDate: selectedDate,
                  );
                  if (picked != null) onDate(picked);
                },
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Hora'),
              subtitle: Text(selectedTime.format(context)),
              trailing: IconButton(
                icon: const Icon(Icons.access_time),
                onPressed: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: selectedTime,
                  );
                  if (picked != null) onTime(picked);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeLevelStep extends StatelessWidget {
  const _TypeLevelStep({
    required this.type,
    required this.level,
    required this.onType,
    required this.onLevel,
  });

  final MatchType type;
  final SkillLevel level;
  final ValueChanged<MatchType> onType;
  final ValueChanged<SkillLevel> onLevel;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const Text('Tipo de jogo'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final option in MatchType.values)
              ChoiceChip(
                label: Text(option.label),
                selected: option == type,
                onSelected: (_) => onType(option),
              ),
          ],
        ),
        const SizedBox(height: 20),
        const Text('Nivel'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final option in SkillLevel.values)
              ChoiceChip(
                label: Text(option.label),
                selected: option == level,
                onSelected: (_) => onLevel(option),
              ),
          ],
        ),
      ],
    );
  }
}

class _LocationStep extends StatelessWidget {
  const _LocationStep({required this.locationName, required this.onChanged});

  final String locationName;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        TextFormField(
          onChanged: onChanged,
          initialValue: locationName,
          decoration: const InputDecoration(
            labelText: 'Nome do local',
            hintText: 'Ex: Arena Vila Madalena',
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 180,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.map, size: 42),
                SizedBox(height: 8),
                Text('Selecao no mapa (mock Google Maps)'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PriceStep extends StatelessWidget {
  const _PriceStep({
    required this.price,
    required this.totalPlayers,
    required this.onPrice,
    required this.onPlayers,
  });

  final double price;
  final int totalPlayers;
  final ValueChanged<double> onPrice;
  final ValueChanged<int> onPlayers;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Text('Valor por jogador: ${AppFormatters.currency(price)}'),
        Slider(
          value: price,
          min: 0,
          max: 50,
          divisions: 10,
          label: AppFormatters.currency(price),
          onChanged: onPrice,
        ),
        const SizedBox(height: 12),
        Text('Total de jogadores: $totalPlayers'),
        Slider(
          value: totalPlayers.toDouble(),
          min: 8,
          max: 22,
          divisions: 14,
          label: '$totalPlayers',
          onChanged: (value) => onPlayers(value.round()),
        ),
      ],
    );
  }
}

class _ReviewStep extends StatelessWidget {
  const _ReviewStep({
    required this.dateTime,
    required this.selectedType,
    required this.selectedLevel,
    required this.locationName,
    required this.price,
    required this.totalPlayers,
  });

  final DateTime dateTime;
  final MatchType selectedType;
  final SkillLevel selectedLevel;
  final String locationName;
  final double price;
  final int totalPlayers;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [
                    primary.withValues(alpha: 0.9),
                    primary.withValues(alpha: 0.72),
                  ],
                ),
              ),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Resumo final do racha',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Sua partida sera publicada para jogadores proximos.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontSize: 13,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      const Icon(Icons.people_alt_outlined, color: Colors.white, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        '$totalPlayers vagas',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.attach_money, color: Colors.white, size: 16),
                      Text(
                        AppFormatters.currency(price),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _ReviewItem(icon: Icons.calendar_month_outlined, label: 'Data', value: AppFormatters.dayHour(dateTime)),
            const SizedBox(height: 10),
            _ReviewItem(icon: Icons.sports_soccer_rounded, label: 'Tipo', value: selectedType.label),
            const SizedBox(height: 10),
            _ReviewItem(icon: Icons.bolt_outlined, label: 'Nivel', value: selectedLevel.label),
            const SizedBox(height: 10),
            _ReviewItem(icon: Icons.location_on_outlined, label: 'Local', value: locationName),
            const SizedBox(height: 10),
            _ReviewItem(
              icon: Icons.people_outline_rounded,
              label: 'Jogadores',
              value: '$totalPlayers',
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.withValues(alpha: 0.18)),
              ),
              child: const Text(
                'Seu racha fica visivel imediatamente para jogadores proximos. Tempo medio para primeiro join: menos de 2 minutos.',
                style: TextStyle(height: 1.35),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Dica: mantenha o chat ativo para fechar o time mais rapido.',
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewItem extends StatelessWidget {
  const _ReviewItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            '$label: $value',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
