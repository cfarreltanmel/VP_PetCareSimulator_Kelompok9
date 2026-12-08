import 'package:flutter_test/flutter_test.dart';
import 'package:pet_care_simulator/features/shop/domain/item.dart';
import 'package:pet_care_simulator/features/shop/domain/pricing_rules.dart';

const catalog = [
  Item(id: 'biskuit', name: 'Biskuit', price: 10, type: ItemType.food),
  Item(id: 'ikan', name: 'Ikan Bakar', price: 25, type: ItemType.food),
  Item(id: 'obat', name: 'Obat', price: 40, type: ItemType.medicine),
  Item(id: 'vitamin', name: 'Vitamin', price: 35, type: ItemType.supplement),
  Item(id: 'bola', name: 'Bola', price: 30, type: ItemType.toy),
];

void main() {
  group('TW-08: diskon 20% berlaku untuk semua item di Day 3', () {
    const expectedDay3 = {
      'biskuit': 8,
      'ikan': 20,
      'obat': 32,
      'vitamin': 28,
      'bola': 24,
    };

    for (final item in catalog) {
      test('${item.name} di Hour 48 harganya ${expectedDay3[item.id]}', () {
        expect(PricingRules.priceAt(item, 48), expectedDay3[item.id]);
      });
    }

    test('Day 3 berlaku sampai Hour 71', () {
      expect(PricingRules.priceAt(catalog.first, 71), 8);
    });

    test('Day 2 (Hour 47) dan Day 4 (Hour 72) harga normal untuk semua item', () {
      for (final item in catalog) {
        expect(PricingRules.priceAt(item, 47), item.price);
        expect(PricingRules.priceAt(item, 72), item.price);
      }
    });
  });
}