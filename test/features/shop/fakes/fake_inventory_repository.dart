import 'dart:async';

import 'package:pet_care_simulator/features/shop/domain/inventory_entry.dart';
import 'package:pet_care_simulator/features/shop/domain/repositories/inventory_repository.dart';

class FakeInventoryRepository implements InventoryRepository {
  FakeInventoryRepository([Map<String, int>? initial])
      : _items = {...?initial};

  final Map<String, int> _items;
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
  Future<int> totalCount() async =>
    _items.values.fold<int>(0, (sum, qty) => sum + qty);

  @override
  Future<void> add(String itemId, int quantity) async {
    _items[itemId] = (_items[itemId] ?? 0) + quantity;
    _changes.add(null);
  }

  @override
  Future<void> remove(String itemId, int quantity) async {
    final current = _items[itemId] ?? 0;
    if (current < quantity) {
      throw StateError('Stok $itemId tidak cukup');
    }
    _items[itemId] = current - quantity;
    _changes.add(null);
  }
}