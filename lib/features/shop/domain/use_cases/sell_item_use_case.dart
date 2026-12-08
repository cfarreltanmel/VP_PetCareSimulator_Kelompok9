import '../../../wallet/domain/repositories/wallet_repository.dart';
import '../../../wallet/domain/transaction.dart';
import '../item.dart';
import '../repositories/inventory_repository.dart';
import '../shop_exception.dart';
import '../pricing_rules.dart';

class SellItemUseCase {
  SellItemUseCase({
    required InventoryRepository inventory,
    required WalletRepository wallet,
  })  : _inventory = inventory,
        _wallet = wallet;

  final InventoryRepository _inventory;
  final WalletRepository _wallet;

  // Jual satu unit [item] dari tas. Harga jual = 50% harga katalog,
  // dibulatkan ke bawah (FR-TKO-04).
  Future<void> call({required Item item, required int hour}) async {
    // (1) Item harus ada di tas. Pesan memakai FR-PET-05 karena SRS
    // tidak menyediakan pesan khusus untuk kasus ini.
    if (await _inventory.quantityOf(item.id) < 1) {
      throw const ShopException('Barang habis');
    }

    final earned = PricingRules.sellPriceOf(item);   

    // (2) Kurangi tas dulu, lalu (3) catat koin masuk.
    await _inventory.remove(item.id, 1);
    await _wallet.record(Transaction(
      hour: hour,
      amount: earned,
      description: 'Jual ${item.name}',
    ));
  }
}