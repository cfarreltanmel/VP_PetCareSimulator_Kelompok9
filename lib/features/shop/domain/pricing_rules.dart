import 'item.dart';

class PricingRules {
  const PricingRules._();

  static const int marketDay = 3;
  static const int marketDiscountPercent = 20;

  // Kapasitas tas (FR-TKO-02). Didefinisikan sekali (NFR-ARS-10).
  static const int maxInventorySlots = 10;

  // Day n = Hour 24(n-1) s.d. 24n-1
  static int dayOf(int hour) => hour ~/ 24 + 1;

  static const int maxMedicinePerDay = 2; // TW-07

  static int priceAt(Item item, int hour) {
    if (dayOf(hour) != marketDay) return item.price;
    return item.price * (100 - marketDiscountPercent) ~/ 100;
  }
}