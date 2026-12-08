import '../../time/domain/rules/time_rules.dart';
import 'item.dart';

class PricingRules {
  const PricingRules._();

  static const int marketDay = 3;
  static const int marketDiscountPercent = 20;
  static const int maxInventorySlots = 10;
  static const int maxMedicinePerDay = 2; // TW-07

  // Batas jumlah beli (FR-TKO-03)
  static const int minBuyQuantity = 1;
  static const int maxBuyQuantity = 5;

  // Harga jual 50% (FR-TKO-04)
  static const int sellPercent = 50;

  static int dayOf(int hour) => TimeRules.dayOf(hour);

  static int priceAt(Item item, int hour) {
    if (dayOf(hour) != marketDay) return item.price;
    return item.price * (100 - marketDiscountPercent) ~/ 100;
  }

  static int sellPriceOf(Item item) => item.price * sellPercent ~/ 100;
}