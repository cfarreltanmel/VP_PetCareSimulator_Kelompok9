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

void main() {
  testWidgets('katalog gagal menampilkan pesan, dan Retry memuat ulang', (tester) async {
    final shop = FakeShopRepository(catalog: [biskuit], failFetch: true);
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
    await tester.pumpAndSettle();

    expect(find.text('Toko tidak bisa dibuka, coba lagi'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    shop.failFetch = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Toko tidak bisa dibuka, coba lagi'), findsNothing);
    expect(find.text('Biskuit'), findsOneWidget);
  });
}