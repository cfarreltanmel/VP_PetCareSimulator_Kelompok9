import 'package:flutter/material.dart';

import 'package:pet_care_simulator/features/achievements/domain/entities/achievment.dart';

class AchievementCard extends StatelessWidget {
  const AchievementCard({super.key, required this.achievement});

  final Achievement achievement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final unlocked = achievement.isUnlocked;

    return Card(
      color: unlocked ? colors.primaryContainer.withValues(alpha: 0.35) : null,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: unlocked
                  ? colors.primaryContainer
                  : colors.surfaceContainerHighest,
              foregroundColor: unlocked
                  ? colors.onPrimaryContainer
                  : colors.onSurfaceVariant,
              child: Icon(
                unlocked ? Icons.emoji_events : Icons.lock_outline,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          achievement.name,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Chip(
                          label: Text('+${achievement.reward} koin'),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    unlocked
                        ? 'Terbuka pada Jam ${achievement.unlockedHour}'
                        : 'Terkunci',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: unlocked
                          ? colors.primary
                          : colors.onSurfaceVariant,
                      fontWeight: unlocked ? FontWeight.w600 : null,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}