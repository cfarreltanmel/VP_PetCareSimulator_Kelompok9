import 'package:flutter_test/flutter_test.dart';
import 'package:pet_care_simulator/core/services/storage_service.dart';
import 'package:pet_care_simulator/features/shop/data/repositories/daily_purchase_repository_implementation.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('TW-07: hitungan Obat harian bertahan setelah app dibuka ulang', () async {
    final storage = StorageService(await SharedPreferences.getInstance());
    await DailyPurchaseRepositoryImpl(storage).recordPurchase('obat', 2, 1);

    final reopened = DailyPurchaseRepositoryImpl(
      StorageService(await SharedPreferences.getInstance()),
    );

    expect(await reopened.purchasedOn('obat', 1), 2);
    expect(await reopened.purchasedOn('obat', 2), 0);
  });
}