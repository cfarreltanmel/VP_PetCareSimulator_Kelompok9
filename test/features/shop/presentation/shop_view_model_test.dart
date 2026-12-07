import 'package:flutter_test/flutter_test.dart';
import 'package:pet_care_simulator/features/shop/domain/item.dart';
import 'package:pet_care_simulator/features/shop/domain/use_cases/buy_item_use_case.dart';
import 'package:pet_care_simulator/features/shop/domain/use_cases/sell_item_use_case.dart';
import 'package:pet_care_simulator/features/shop/presentation/view_models/shop_view_model.dart';

import '../fakes/fake_daily_purchase_repository.dart';
import '../fakes/fake_inventory_repository.dart';
import '../fakes/fake_shop_repository.dart';
import '../fakes/fake_wallet_repository.dart';

const biskuit = Item(id: 'biskuit', name: 'Biskuit', price: 10, type: ItemType.food);
const bola = Item(id: 'bola', name: 'Bola', price: 30, type: ItemType.toy);

void main() {
  late FakeShopRepository shop;
  late FakeInventoryRepository inventory;
  late FakeWalletRepository wallet;
  late ShopViewModel vm;

  setUp(() {
    shop = FakeShopRepository(catalog: [biskuit, bola]);
    inventory = FakeInventoryRepository({'biskuit': 2});
    wallet = FakeWalletRepository();
    final daily = FakeDailyPurchaseRepository();

    vm = ShopViewModel(
      shop: shop,
      inventory: inventory,
      buyItem: BuyItemUseCase(
        shop: shop,
        inventory: inventory,
        wallet: wallet,
        daily: daily,
      ),
      sellItem: SellItemUseCase(inventory: inventory, wallet: wallet),
      currentHour: () => 0,
    );
  });

  tearDown(() => vm.dispose());

  test('TC-26: tombol Buy ditekan tiga kali hanya memicu satu pembelian', () async {
    final first = vm.buy(biskuit);
    final second = vm.buy(biskuit);
    final third = vm.buy(biskuit);
    await Future.wait([first, second, third]);

    expect(shop.purchaseCalls, 1);
    expect(await wallet.balance(), 90);
    expect(await inventory.quantityOf('biskuit'), 3);
  });

  test('penolakan Bola ×2 menghasilkan pesan dan tidak menghubungi server', () async {
    vm.setQuantity(2);
    await vm.buy(bola);

    expect(vm.takeMessage(), 'Bola maksimal 1');
    expect(vm.takeMessage(), isNull); // pesan hanya diambil sekali
    expect(shop.purchaseCalls, 0);
    expect(vm.isBusy, isFalse);
  });
}