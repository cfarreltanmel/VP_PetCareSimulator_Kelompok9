import 'package:pet_care_simulator/features/shop/domain/item.dart';
import 'package:pet_care_simulator/features/shop/domain/repositories/shop_repository.dart';

class FakeShopRepository implements ShopRepository {
  FakeShopRepository({
    this.catalog = const [],
    this.failPurchase = false,
    this.failFetch = false,
  });

  final List<Item> catalog;
  bool failPurchase;
  bool failFetch;

  // Dihitung agar test bisa membuktikan server tidak dihubungi.
  int purchaseCalls = 0;

  @override
  Future<List<Item>> fetchCatalog() async {
    if (failFetch) throw Exception('shop_unavailable');
    return catalog;
  }

  @override
  Future<void> purchase(String itemId, int quantity) async {
    purchaseCalls++;
    if (failPurchase) throw Exception('shop_busy');
  }
}