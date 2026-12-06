import 'package:flutter_test/flutter_test.dart';
import 'package:pet_care_simulator/features/shop/domain/item.dart';
import 'package:pet_care_simulator/features/shop/domain/shop_exception.dart';
import 'package:pet_care_simulator/features/shop/domain/use_cases/buy_item_use_case.dart';
import 'package:pet_care_simulator/features/wallet/domain/transaction.dart';

import '../fakes/fake_inventory_repository.dart';
import '../fakes/fake_daily_purchase_repository.dart';
import '../fakes/fake_shop_repository.dart';
import '../fakes/fake_wallet_repository.dart';

const biskuit = Item(
  id: 'biskuit',
  name: 'Biskuit',
  price: 10,
  type: ItemType.food,
);
const ikan = Item(
  id: 'ikan',
  name: 'Ikan Bakar',
  price: 25,
  type: ItemType.food,
);
const bola = Item(id: 'bola', name: 'Bola', price: 30, type: ItemType.toy);
const obat = Item(id: 'obat', name: 'Obat', price: 40, type: ItemType.medicine);

void main() {
  late FakeShopRepository shop;
  late FakeInventoryRepository inventory;
  late FakeWalletRepository wallet;
  late BuyItemUseCase buy;
  late FakeDailyPurchaseRepository daily;

  // Memastikan pesan penolakan sama persis dengan SRS.
  Future<void> expectRejected(Future<void> action, String message) {
    return expectLater(
      action,
      throwsA(
        isA<ShopException>().having((e) => e.message, 'message', message),
      ),
    );
  }

  setUp(() {
    shop = FakeShopRepository(catalog: [biskuit, ikan, bola, obat]);
    inventory = FakeInventoryRepository({'biskuit': 2});
    wallet = FakeWalletRepository();
    daily = FakeDailyPurchaseRepository();
    buy = BuyItemUseCase(
      shop: shop,
      inventory: inventory,
      wallet: wallet,
      daily: daily,
    );
  });

  test(
    'TC-11: beli Biskuit x3 mengurangi 30 koin dan menambah 3 Biskuit',
    () async {
      await buy(item: biskuit, quantity: 3, hour: 0);

      expect(await wallet.balance(), 70);
      expect(await inventory.quantityOf('biskuit'), 5);

      final latest = (await wallet.watchTransactions().first).first;
      expect(latest.amount, -30);
      expect(latest.description, 'Beli Biskuit ×3');
    },
  );

  test('TC-12: tas penuh menolak pembelian tanpa menghubungi server', () async {
    inventory = FakeInventoryRepository({'biskuit': 9});
    buy = BuyItemUseCase(shop: shop, inventory: inventory, wallet: wallet, daily: daily);

    await expectRejected(buy(item: biskuit, quantity: 2, hour: 0), 'Tas penuh');

    expect(shop.purchaseCalls, 0);
    expect(await wallet.balance(), 100);
  });

  test('TC-13: server gagal tidak mengubah koin maupun tas', () async {
    shop.failPurchase = true;

    await expectRejected(
      buy(item: ikan, quantity: 1, hour: 0),
      'Toko sedang sibuk, coba lagi',
    );

    expect(shop.purchaseCalls, 1);
    expect(await wallet.balance(), 100);
    expect(await inventory.quantityOf('ikan'), 0);
    expect(await wallet.watchTransactions().first, isEmpty);
  });

  test('TC-14: Bola tidak boleh dibeli dua kali', () async {
    inventory = FakeInventoryRepository({'bola': 1});
    buy = BuyItemUseCase(shop: shop, inventory: inventory, wallet: wallet, daily: daily);

    await expectRejected(
      buy(item: bola, quantity: 1, hour: 0),
      'Bola maksimal 1',
    );

    expect(shop.purchaseCalls, 0);
  });
  test('TW-07: Obat maksimal 2 per hari, Obat ×3 sekaligus ditolak', () async {
    await expectLater(
      buy(item: obat, quantity: 3, hour: 0),
      throwsA(
        isA<ShopException>().having(
          (e) => e.message,
          'message',
          'Stok Obat habis',
        ),
      ),
    );
    expect(shop.purchaseCalls, 0);
  });

  test('TW-07: pembelian Obat ketiga di hari yang sama ditolak', () async {
    await wallet.record(
      const Transaction(hour: 0, amount: 200, description: 'Uang test'),
    );

    await buy(item: obat, quantity: 2, hour: 0);
    await expectLater(
      buy(item: obat, quantity: 1, hour: 5),
      throwsA(
        isA<ShopException>().having(
          (e) => e.message,
          'message',
          'Stok Obat habis',
        ),
      ),
    );
    expect(shop.purchaseCalls, 1);
    expect(await inventory.quantityOf('obat'), 2);
  });

  test('TW-07: batas direset pada Day berikutnya (Hour 24)', () async {
    await wallet.record(
      const Transaction(hour: 0, amount: 200, description: 'Uang test'),
    );

    await buy(item: obat, quantity: 2, hour: 0);
    await buy(item: obat, quantity: 2, hour: 24);

    expect(await inventory.quantityOf('obat'), 4);
  });

  test(
    'TW-08: pada Day 3 (Hour 48) Biskuit diskon 20% menjadi 8 koin',
    () async {
      await buy(item: biskuit, quantity: 1, hour: 48);

      expect(await wallet.balance(), 92);

      final latest = (await wallet.watchTransactions().first).first;
      expect(latest.amount, -8);
    },
  );

  test('TW-08: Hour 47 (Day 2) dan Hour 72 (Day 4) tidak diskon', () async {
    await buy(item: biskuit, quantity: 1, hour: 47);
    expect(await wallet.balance(), 90);

    await buy(item: biskuit, quantity: 1, hour: 72);
    expect(await wallet.balance(), 80);
  });
}
