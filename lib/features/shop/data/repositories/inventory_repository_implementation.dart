import 'dart:async';

import '../../../../core/services/storage_service.dart';
import '../../domain/inventory_entry.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../../domain/inventory_rules.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  InventoryRepositoryImpl(this._storage) {
    final data = _storage.readJson(_storageKey);
    if (data == null) {
      // Pertama kali dibuka: isi awal sesuai S0.
      _items.addAll(InventoryRules.startingItems);
    } else {
      final list = data['items'] as List<dynamic>;
      for (final e in list) {
        final json = e as Map<String, dynamic>;
        _items[json['itemId'] as String] = json['quantity'] as int;
      }
    }
  }

  static const _storageKey = 'inventory';

  final StorageService _storage;
  final Map<String, int> _items = {};
  final _changes = StreamController<void>.broadcast();

  List<InventoryEntry> _snapshot() => [
    for (final e in _items.entries)
      if (e.value > 0) InventoryEntry(itemId: e.key, quantity: e.value),
  ];

  @override
  Stream<List<InventoryEntry>> watchInventory() async* {
    yield _snapshot();
    await for (final _ in _changes.stream) {
      yield _snapshot();
    }
  }

  @override
  Future<int> quantityOf(String itemId) async => _items[itemId] ?? 0;

  @override
  Future<int> totalCount() async => _items.values.fold<int>(0, (s, q) => s + q);

  @override
  Future<void> add(String itemId, int quantity) async {
    _items[itemId] = (_items[itemId] ?? 0) + quantity;
    await _save();
    _changes.add(null);
  }

  @override
  Future<void> remove(String itemId, int quantity) async {
    final current = _items[itemId] ?? 0;
    if (current < quantity) {
      throw StateError('Stok $itemId tidak cukup');
    }
    _items[itemId] = current - quantity;
    await _save();
    _changes.add(null);
  }

  Future<void> _save() => _storage.writeJson(_storageKey, {
    'items': [
      for (final e in _items.entries)
        if (e.value > 0) {'itemId': e.key, 'quantity': e.value},
    ],
  });
}
