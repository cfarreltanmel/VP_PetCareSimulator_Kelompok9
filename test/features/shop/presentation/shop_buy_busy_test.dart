import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pet_care_simulator/features/shop/domain/item.dart';
import 'package:pet_care_simulator/features/shop/domain/use_cases/buy_item_use_case.dart';
import 'package:pet_care_simulator/features/shop/domain/use_cases/sell_item_use_case.dart';
import 'package:pet_care_simulator/features/shop/presentation/view_models/shop_view_model.dart';
import 'package:pet_care_simulator/features/shop/presentation/views/shop_screen.dart';

import '../fakes/fake_daily_purchase_repository.dart';
import '../fakes/fake_game_clock_repository.dart';
import '../fakes/fake_inventory_repository.dart';
import '../fakes/fake_shop_repository.dart';
import '../fakes/fake_wallet_repository.dart';

const biskuit = Item(id: 'biskuit', name: 'Biskuit', price: 10, type: ItemType.food);

// Pembelian ditahan sampai [gate] diselesaikan, supaya bisa memeriksa keadaan tombol saat request masih berjalan.
class _GatedShop extends FakeShopRepository {
  _GatedShop({required List<Item> catalog}) : super(catalog: catalog);

  final gate = Completer<void>();

  @override
  Future<void> purchase(String itemId, int quantity) async {
    purchaseCalls++;
    await gate.future;
  }
}

void main() {
  testWidgets('tombol Buy nonaktif selama pembelian berjalan, lalu aktif lagi', (tester) async {
    final shop = _GatedShop(catalog: [biskuit]);
    final inventory = FakeInventoryRepository();
    final wallet = FakeWalletRepository();

    final vm = ShopViewModel(
      shop: shop,
      inventory: inventory,
      clock: FakeGameClockRepository(0),
      buyItem: BuyItemUseCase(
        shop: shop,
        inventory: inventory,
        wallet: wallet,
        daily: FakeDailyPurchaseRepository(),
      ),
      sellItem: SellItemUseCase(inventory: inventory, wallet: wallet),
    );
    addTearDown(vm.dispose);

    await tester.pumpWidget(MaterialApp(home: Scaffold(body: ShopScreen(viewModel: vm))));
    await tester.pump();

    final buyButton = find.widgetWithText(ElevatedButton, 'Buy');
    expect(tester.widget<ElevatedButton>(buyButton).onPressed, isNotNull);

    await tester.tap(find.text('Buy'));
    await tester.pump();

    // Saat request berjalan, tombol harus nonaktif (NFR-UX-01).
    expect(tester.widget<ElevatedButton>(buyButton).onPressed, isNull);
    expect(shop.purchaseCalls, 1);

    // Selesaikan request. Pakai pump, bukan pumpAndSettle,
    // karena LinearProgressIndicator terus beranimasi.
    shop.gate.complete();
    await tester.pump();
    await tester.pump();

    expect(tester.widget<ElevatedButton>(buyButton).onPressed, isNotNull);
    expect(await wallet.balance(), 90);
  });
}