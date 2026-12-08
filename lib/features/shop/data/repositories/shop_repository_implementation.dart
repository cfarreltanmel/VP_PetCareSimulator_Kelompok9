import '../../domain/item.dart';
import '../../domain/repositories/shop_repository.dart';
import '../data_sources/shop_service.dart';

class ShopRepositoryImpl implements ShopRepository {
  ShopRepositoryImpl(this._service);

  final ShopService _service;

  @override
  Future<List<Item>> fetchCatalog() async {
    final raw = await _service.fetchCatalog();
    return raw
        .map((m) => Item(
              id: m['id'] as String,
              name: m['name'] as String,
              price: m['price'] as int,
              type: ItemType.values.byName(m['type'] as String),
            ))
        .toList();
  }

  @override
  Future<void> purchase(String itemId, int quantity) =>
      _service.purchase(itemId, quantity);
}