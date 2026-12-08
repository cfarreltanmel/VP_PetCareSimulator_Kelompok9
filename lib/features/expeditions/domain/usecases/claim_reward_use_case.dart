import '../../../achievements/domain/achievement_tracker.dart';
import '../../../time/domain/repositories/game_clock_repository.dart'; // sesuaikan
import '../../../shop/domain/item.dart';
import '../../../shop/domain/pricing_rules.dart';
import '../../../shop/domain/repositories/inventory_repository.dart';
import '../../../shop/domain/repositories/shop_repository.dart';
import '../../../wallet/domain/repositories/wallet_repository.dart';
import '../../../wallet/domain/transaction.dart';
import '../exceptions/expedition_exception.dart';
import 'package:pet_care_simulator/features/expeditions/domain/rules/expedition_rules.dart';
import '../repositories/expedition_repository.dart';

class ClaimRewardUseCase {
  ClaimRewardUseCase({
    required ExpeditionRepository expeditions,
    required WalletRepository wallet,
    required InventoryRepository inventory,
    required ShopRepository shop,
    required GameClockRepository clock,
    required AchievementTracker achievements,
  })  : _expeditions = expeditions,
        _wallet = wallet,
        _inventory = inventory,
        _shop = shop,
        _clock = clock,
        _achievements = achievements;

  final ExpeditionRepository _expeditions;
  final WalletRepository _wallet;
  final InventoryRepository _inventory;
  final ShopRepository _shop;
  final GameClockRepository _clock;
  final AchievementTracker _achievements;

  final Set<String> _inFlight = {};

  Future<void> call(String rewardId) async {
    if (!_inFlight.add(rewardId)) return; 
    try {
      final matches =
          _expeditions.pendingRewards.where((r) => r.id == rewardId);
      if (matches.isEmpty) return; // sudah diklaim
      final pending = matches.first;

      final bagFull =
          await _inventory.totalCount() >= PricingRules.maxInventorySlots;
      List<Item> catalog = const [];
      if (bagFull) {
        try {
          catalog = await _shop.fetchCatalog();
        } catch (_) {
          throw const RewardFailedException(); 
        }
      }

      final reward =
          await _expeditions.claimRewardFromServer(pending.destinationId);
      final hour = _clock.currentHour;

      await _wallet.record(Transaction(
        hour: hour,
        amount: reward.coins,
        description: ExpeditionRules.rewardTitle(pending.destinationName),
      ));
      await _achievements.onTransactionRecorded();

      final itemId = reward.itemId;
      if (itemId != null) {
        if (bagFull) {
          final price = catalog.firstWhere((i) => i.id == itemId).price;
          await _wallet.record(Transaction(
            hour: hour,
            amount: ExpeditionRules.fullBagRefund(price),
            description: ExpeditionRules.fullBagTitle,
          ));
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