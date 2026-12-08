import 'package:flutter/material.dart';

import 'package:pet_care_simulator/features/expeditions/domain/entities/destinations.dart';

class DestinationCard extends StatelessWidget {
  const DestinationCard({
    super.key,
    required this.destination,
    required this.canDepart,
    required this.onDepart,
  });

  final Destination destination;
  final bool canDepart;
  final VoidCallback onDepart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final metaStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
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
                    destination.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Chip(
                    label: Text('${destination.hours} jam'),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                Text(
                  'Min. tahap: ${destination.minStage.label}',
                  style: metaStyle,
                ),
                Text(
                  'Min. energi: ${destination.minEnergy}',
                  style: metaStyle,
                ),
                Text(
                  'Biaya energi: -${destination.energyCost}',
                  style: metaStyle,
                ),
                Text(
                  'Hadiah: ${destination.coinMin}–${destination.coinMax} koin',
                  style: metaStyle,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: canDepart ? onDepart : null,
                icon: const Icon(Icons.explore),
                label: const Text('Berangkat'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}