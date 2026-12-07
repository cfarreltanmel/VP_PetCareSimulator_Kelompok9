import 'package:flutter_test/flutter_test.dart';
import 'package:pet_care_simulator/features/shop/domain/item.dart';
import 'package:pet_care_simulator/features/shop/domain/shop_exception.dart';
import 'package:pet_care_simulator/features/shop/domain/use_cases/sell_item_use_case.dart';
import 'package:pet_care_simulator/features/wallet/domain/transaction.dart';

import '../fakes/fake_inventory_repository.dart';
import '../fakes/fake_wallet_repository.dart';

const biskuit = Item(id: 'biskuit', name: 'Biskuit', price: 10, type: ItemType.food);
const ikan = Item(id: 'ikan', name: 'Ikan Bakar', price: 25, type: ItemType.food);

void main() {
  late FakeInventoryRepository inventory;
  late FakeWalletRepository wallet;
  late SellItemUseCase sell;

  setUp(() {
    inventory = FakeInventoryRepository({'ikan': 1, 'biskuit': 1});
    wallet = FakeWalletRepository();
    sell = SellItemUseCase(inventory: inventory, wallet: wallet);
  });

  test('TC-15: jual Ikan Bakar (+12) lalu Biskuit (+5)', () async {
    await sell(item: ikan, hour: 0);
    expect(await wallet.balance(), 112);
    expect(await inventory.quantityOf('ikan'), 0);

    await sell(item: biskuit, hour: 0);
    expect(await wallet.balance(), 117);

    final history = await wallet.watchTransactions().first;
    expect(history.map((t) => t.description), ['Jual Biskuit', 'Jual Ikan Bakar']);
  });

  test('menjual item yang tidak ada di tas ditolak', () async {
    await expectLater(
      sell(item: ikan, hour: 0).then((_) => inventory.quantityOf('ikan')),
      completion(0),
    );
    // Stok nol sekarang: penjualan kedua harus ditolak.
    await expectLater(
      sell(item: ikan, hour: 0),
      throwsA(isA<ShopException>().having((e) => e.message, 'message', 'Barang habis')),
    );
  });

  test('menjual item yang tidak ada di tas ditolak tanpa mengubah koin', () async {
    inventory = FakeInventoryRepository(); // tas kosong
    sell = SellItemUseCase(inventory: inventory, wallet: wallet);

    await expectLater(
        sell(item: ikan, hour: 0),
        throwsA(isA<ShopException>().having((e) => e.message, 'message', 'Barang habis')),
    );
    expect(await wallet.balance(), 100);
    }); 
}