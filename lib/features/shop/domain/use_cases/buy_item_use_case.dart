import '../../../wallet/domain/repositories/wallet_repository.dart';
import '../../../wallet/domain/transaction.dart';
import '../item.dart';
import '../pricing_rules.dart';
import '../repositories/daily_purchase_repository.dart';
import '../repositories/inventory_repository.dart';
import '../repositories/shop_repository.dart';
import '../shop_exception.dart';

class BuyItemUseCase {
  BuyItemUseCase({
    required ShopRepository shop,
    required InventoryRepository inventory,
    required WalletRepository wallet,
    required DailyPurchaseRepository daily,
  })  : _shop = shop,
        _inventory = inventory,
        _wallet = wallet,
        _daily = daily;

  final ShopRepository _shop;
  final InventoryRepository _inventory;
  final WalletRepository _wallet;
  final DailyPurchaseRepository _daily;

  Future<void> call({
    required Item item,
    required int quantity,
    required int hour,
  }) async {
    final day = PricingRules.dayOf(hour);
    final total = PricingRules.priceAt(item, hour) * quantity;

    // (1) Bola maksimal 1 (FR-TKO-03)
    if (item.type == ItemType.toy) {
      final alreadyOwned = await _inventory.quantityOf(item.id) > 0;
      if (quantity > 1 || alreadyOwned) {
        throw const ShopException('Bola maksimal 1');
      }
    }

    // (2) Obat maksimal 2 per hari (TW-07)
    if (item.type == ItemType.medicine) {
      final bought = await _daily.purchasedOn(item.id, day);
      if (bought + quantity > PricingRules.maxMedicinePerDay) {
        throw const ShopException('Stok Obat habis');
      }
    }

    // (3) Koin cukup (FR-TKO-03, FR-TKO-07)
    if (await _wallet.balance() < total) {
      throw const ShopException('Koin tidak cukup');
    }

    // (4) Tas muat (FR-TKO-02)
    final used = await _inventory.totalCount();
    if (used + quantity > PricingRules.maxInventorySlots) {
      throw const ShopException('Tas penuh');
    }

    // (5) Server. Penolakan (1)-(4) tidak sampai ke sini.
    try {
      await _shop.purchase(item.id, quantity);
    } catch (_) {
      throw const ShopException('Toko sedang sibuk, coba lagi');
    }

    // (6) Sukses: catat koin, tambah item, catat hitungan harian
    await _wallet.record(Transaction(
      hour: hour,
      amount: -total,
      description: 'Beli ${item.name} ×$quantity',
    ));
    await _inventory.add(item.id, quantity);
    if (item.type == ItemType.medicine) {
      await _daily.recordPurchase(item.id, quantity, day);
    }
  }
}