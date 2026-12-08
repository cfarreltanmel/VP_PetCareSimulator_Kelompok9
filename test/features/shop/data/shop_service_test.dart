import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pet_care_simulator/features/shop/data/data_sources/shop_service.dart';
import 'package:pet_care_simulator/features/shop/data/repositories/shop_repository_implementation.dart';
import 'package:pet_care_simulator/features/shop/domain/item.dart';

void main() {
  test('NFR-TST-02: failureRate 1.0 membuat katalog selalu gagal', () async {
    final service = ShopService(failureRate: 1.0, random: Random(42));

    await expectLater(
      service.fetchCatalog(),
      throwsA(isA<Exception>().having((e) => e.toString(), 'text', contains('shop_unavailable'))),
    );
  });

  test('NFR-TST-02: failureRate 0 memuat 5 item dan tipenya terpetakan', () async {
    final repo = ShopRepositoryImpl(ShopService(failureRate: 0, random: Random(42)));

    final catalog = await repo.fetchCatalog();

    expect(catalog.length, 5);
    expect(catalog.firstWhere((i) => i.id == 'bola').type, ItemType.toy);
  });

  test('NFR-TST-02: failureRate 1.0 membuat pembelian gagal dengan shop_busy', () async {
    final service = ShopService(failureRate: 1.0, random: Random(42));

    await expectLater(
      service.purchase('biskuit', 1),
      throwsA(isA<Exception>().having((e) => e.toString(), 'text', contains('shop_busy'))),
    );
  });
}