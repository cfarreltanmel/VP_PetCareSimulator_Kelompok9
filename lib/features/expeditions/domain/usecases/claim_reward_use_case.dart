import 'package:pet_care_simulator/features/expeditions/domain/exceptions/expedition_exception.dart';
import 'package:pet_care_simulator/features/expeditions/domain/repositories/expedition_repository.dart';
import 'package:pet_care_simulator/features/shop/domain/repositories/inventory_repository.dart';
import 'package:pet_care_simulator/features/shop/domain/repositories/shop_repository.dart';
import 'package:pet_care_simulator/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:pet_care_simulator/features/shop/domain/pricing_rules.dart';
import 'package:pet_care_simulator/features/time/domain/repositories/game_clock_repository.dart';
import 'package:pet_care_simulator/features/wallet/domain/transaction.dart';
import 'package:pet_care_simulator/features/expeditions/domain/rules/expedition_rules.dart';
import 'package:pet_care_simulator/features/shop/domain/item.dart';


class ClaimRewardUseCase {
  ClaimRewardUseCase({
    required ExpeditionRepository expeditions,
    required WalletRepository wallet,
    required InventoryRepository inventory,
    required ShopRepository shop,
    required GameClockRepository clock,
  })  : _expeditions = expeditions,
        _wallet = wallet,
        _inventory = inventory,
        _shop = shop,
        _clock = clock;

  final ExpeditionRepository _expeditions;
  final WalletRepository _wallet;
  final InventoryRepository _inventory;
  final ShopRepository _shop;
  final GameClockRepository _clock;

  // Guard tap ganda (FR-EKS-05, TC-19). Use case ini harus satu instance.
  final Set<String> _inFlight = {};

  /// Melempar [RewardFailedException] bila server gagal. Reward tetap pending.
  Future<void> call(String rewardId) async {
    if (!_inFlight.add(rewardId)) return;
    try {
      final matches =
          _expeditions.pendingRewards.where((r) => r.id == rewardId);
      if (matches.isEmpty) return; // sudah diklaim
      final pending = matches.first;

      // Tas penuh -> ambil harga SEBELUM mengundi hadiah di server,
      // supaya kegagalan katalog tidak membuang hasil undian.
      final bagFull =
          await _inventory.totalCount() >= PricingRules.maxInventorySlots;
      List<Item> catalog = const [];
      if (bagFull) {
        try {
          catalog = await _shop.fetchCatalog();
        } catch (_) {
          throw const RewardFailedException(); // belum ada yang berubah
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

      final itemId = reward.itemId;
      if (itemId != null) {
        if (bagFull) {
          final price = catalog.firstWhere((i) => i.id == itemId).price;
          await _wallet.record(Transaction(
            hour: hour,
            amount: ExpeditionRules.fullBagRefund(price),
            description: ExpeditionRules.fullBagTitle,
          ));
        } else {
          await _inventory.add(itemId, 1);
        }
      }

      await _expeditions.markRewardClaimed(rewardId);
    } finally {
      _inFlight.remove(rewardId);
    }
  }
}