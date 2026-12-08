import '../../../achievements/domain/achievement_tracker.dart';
import '../../../time/domain/repositories/game_clock_repository.dart';
import '../../../shop/domain/pricing_rules.dart';
import '../../../shop/domain/repositories/inventory_repository.dart';
import '../../../wallet/domain/repositories/wallet_repository.dart';
import '../../../wallet/domain/transaction.dart';

import 'package:pet_care_simulator/features/expeditions/domain/rules/expedition_rules.dart';

import '../repositories/expedition_repository.dart';

class ClaimRewardUseCase {
  ClaimRewardUseCase({
    required ExpeditionRepository expeditions,
    required WalletRepository wallet,
    required InventoryRepository inventory,
    required GameClockRepository clock,
    required AchievementTracker achievements,
  }) : _expeditions = expeditions,
       _wallet = wallet,
       _inventory = inventory,
       _clock = clock,
       _achievements = achievements;

  final ExpeditionRepository _expeditions;
  final WalletRepository _wallet;
  final InventoryRepository _inventory;
  final GameClockRepository _clock;
  final AchievementTracker _achievements;

  final Set<String> _inFlight = {};

  Future<void> call(String rewardId) async {
    if (!_inFlight.add(rewardId)) return;
    try {
      final matches = _expeditions.pendingRewards.where(
        (r) => r.id == rewardId,
      );
      if (matches.isEmpty) return;
      final pending = matches.first;

      // Server mengundi hadiah. Gagal -> RewardFailedException, reward tetap.
      final reward = await _expeditions.claimRewardFromServer(
        pending.destinationId,
      );
      final hour = _clock.currentHour;

      final itemId = reward.itemId;
      final bagFull =
          itemId != null &&
          await _inventory.totalCount() >= PricingRules.maxInventorySlots;
      final refund = bagFull
          ? ExpeditionRules.fullBagRefund(ExpeditionRules.basePriceOf(itemId))
          : 0;

      await _wallet.record(
        Transaction(
          hour: hour,
          amount: reward.coins,
          description: ExpeditionRules.rewardTitle(pending.destinationName),
        ),
      );
      await _achievements.onTransactionRecorded();

      if (itemId != null) {
        if (bagFull) {
          await _wallet.record(
            Transaction(
              hour: hour,
              amount: refund,
              description: ExpeditionRules.fullBagTitle,
            ),
          );
          await _achievements.onTransactionRecorded();
        } else {
          await _inventory.add(itemId, 1);
        }
      }

      await _expeditions.markRewardClaimed(rewardId);
      await _achievements.onExpeditionRewardClaimed();
    } finally {
      _inFlight.remove(rewardId);
    }
  }
}
