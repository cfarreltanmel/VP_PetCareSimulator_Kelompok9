import 'package:pet_care_simulator/features/shop/domain/repositories/daily_purchase_repository.dart';

class FakeDailyPurchaseRepository implements DailyPurchaseRepository {
  final Map<String, int> _counts = {};

  String _key(String itemId, int day) => '$itemId:$day';

  @override
  Future<int> purchasedOn(String itemId, int day) async =>
      _counts[_key(itemId, day)] ?? 0;

  @override
  Future<void> recordPurchase(String itemId, int quantity, int day) async {
    final key = _key(itemId, day);
    _counts[key] = (_counts[key] ?? 0) + quantity;
  }
}