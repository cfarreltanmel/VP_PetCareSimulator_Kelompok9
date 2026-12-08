import 'package:flutter/material.dart';

import '../../domain/models/pet.dart';
import 'pet_stat_bar.dart';

class PetStatusCard extends StatelessWidget {
  const PetStatusCard({
    super.key,
    required this.pet,
    required this.activityLabel,
  });

  final Pet pet;
  final String activityLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = _statusColor(theme.colorScheme, pet.status);
    final metaStyle = theme.textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w500,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    pet.name,
                    style: theme.textTheme.headlineSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Chip(
                    label: Text(pet.status.label),
                    backgroundColor: statusColor.withValues(alpha: 0.15),
                    side: BorderSide(color: statusColor),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                Text('Tahap: ${pet.stage.label}', style: metaStyle),
                Text('Umur: ${pet.age} jam', style: metaStyle),
                Text('CP: ${pet.carePoints}', style: metaStyle),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.explore_outlined,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    activityLabel,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            PetStatBar(
              label: 'Hunger',
              value: pet.hunger,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 12),
            PetStatBar(
              label: 'Happiness',
              value: pet.happiness,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            PetStatBar(
              label: 'Energy',
              value: pet.energy,
              color: theme.colorScheme.tertiary,
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(ColorScheme colors, PetStatus status) => switch (status) {
    PetStatus.sakit => colors.error,
    PetStatus.lapar => colors.secondary,
    PetStatus.lelah => colors.tertiary,
    PetStatus.sehat => colors.primary,
  };
}
