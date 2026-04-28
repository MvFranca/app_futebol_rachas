import 'package:flutter/material.dart';

import '../../../../core/models/racha_models.dart';
import '../../../../core/utils/formatters.dart';

class RachaListTile extends StatelessWidget {
  const RachaListTile({
    super.key,
    required this.match,
    required this.onTap,
    required this.onFavorite,
    required this.onQuickJoin,
  });

  final RachaMatch match;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final VoidCallback onQuickJoin;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(match.type.icon, color: primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      match.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${match.type.label} • ${match.level.label}',
                      style: TextStyle(color: Colors.grey.shade700, fontSize: 12.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${match.distanceKm.toStringAsFixed(1)} km • ${AppFormatters.currency(match.price)}'
                      ' • ${match.slotsTaken}/${match.totalSlots}',
                      style: TextStyle(color: Colors.grey.shade700, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      match.isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: match.isFavorite ? Colors.red : Colors.black45,
                    ),
                    onPressed: onFavorite,
                  ),
                  FilledButton.tonal(
                    onPressed: onQuickJoin,
                    child: const Text('Entrar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
