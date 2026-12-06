abstract class DailyPurchaseRepository {
  // Jumlah [itemId] yang sudah dibeli pada [day] (Day n, lihat PricingRules.dayOf).
  Future<int> purchasedOn(String itemId, int day);

  // Catat pembelian yang sudah sukses dari server.
  Future<void> recordPurchase(String itemId, int quantity, int day);
}