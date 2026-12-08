import 'package:flutter/material.dart';

import 'package:pet_care_simulator/features/achievements/presentation/view_model/achievement_view_model.dart';
import 'package:pet_care_simulator/features/achievements/presentation/widgets/achievement_card.dart';
import 'package:pet_care_simulator/features/achievements/presentation/widgets/achievement_progress_card.dart';

class AchievementScreen extends StatelessWidget {
  const AchievementScreen({super.key, required this.viewModel});

  final AchievementViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final items = viewModel.achievements;
        final unlockedCount = items.where((a) => a.isUnlocked).length;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AchievementProgressCard(
              unlockedCount: unlockedCount,
              totalCount: items.length,
            ),
            const SizedBox(height: 16),
            for (final achievement in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AchievementCard(achievement: achievement),
              ),
          ],
        );
      },
    );
  }
}