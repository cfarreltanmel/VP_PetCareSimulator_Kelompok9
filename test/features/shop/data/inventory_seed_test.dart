import 'package:flutter_test/flutter_test.dart';
import 'package:pet_care_simulator/core/services/storage_service.dart';
import 'package:pet_care_simulator/features/shop/data/repositories/inventory_repository_implementation.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('S0: tas berisi 2 Biskuit saat pertama kali app dibuka', () async {
    final storage = StorageService(await SharedPreferences.getInstance());
    final inv = InventoryRepositoryImpl(storage);

    expect(await inv.quantityOf('biskuit'), 2);
    expect(await inv.totalCount(), 2);
  });

  test('Biskuit yang sudah habis tidak diisi ulang saat app dibuka lagi', () async {
    final storage = StorageService(await SharedPreferences.getInstance());
    await InventoryRepositoryImpl(storage).remove('biskuit', 2);

    final reopened = InventoryRepositoryImpl(
      StorageService(await SharedPreferences.getInstance()),
    );
    expect(await reopened.quantityOf('biskuit'), 0);
  });
}