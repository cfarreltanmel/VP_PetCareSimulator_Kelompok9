import '../../../../core/services/storage_service.dart';
import '../../domain/repositories/daily_purchase_repository.dart';

class DailyPurchaseRepositoryImpl implements DailyPurchaseRepository {
  DailyPurchaseRepositoryImpl(this._storage) {
    final data = _storage.readJson(_storageKey);
    if (data != null) {
      final counts = data['counts'] as Map<String, dynamic>;
      counts.forEach((k, v) => _counts[k] = v as int);
    }
  }

  static const _storageKey = 'daily_purchases';

  final StorageService _storage;
  final Map<String, int> _counts = {};

  static String _countKey(String itemId, int day) => '$itemId:$day';

  @override
  Future<int> purchasedOn(String itemId, int day) async =>
      _counts[_countKey(itemId, day)] ?? 0;

  @override
  Future<void> recordPurchase(String itemId, int quantity, int day) async {
    final key = _countKey(itemId, day);
    _counts[key] = (_counts[key] ?? 0) + quantity;
    await _storage.writeJson(_storageKey, {'counts': _counts});
  }
}