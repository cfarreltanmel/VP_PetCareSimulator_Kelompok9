import 'package:flutter_test/flutter_test.dart';
import 'package:pet_care_simulator/core/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late StorageService storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = await StorageService.create();
  });

  test('readJson returns null when key does not exist', () {
    expect(storage.readJson('missing'), isNull);
  });

  test('writeJson and readJson round-trip nested maps and lists', () async {
    final payload = {
      'hour': 24,
      'pets': [
        {'id': 'p1', 'name': 'Mochi', 'hunger': 20},
      ],
      'meta': {'firstPetSet': true},
    };

    await storage.writeJson('game_state', payload);

    expect(storage.readJson('game_state'), equals(payload));
  });

  test('remove deletes only the specified key', () async {
    await storage.writeJson('a', {'value': 1});
    await storage.writeJson('b', {'value': 2});

    await storage.remove('a');

    expect(storage.readJson('a'), isNull);
    expect(storage.readJson('b'), equals({'value': 2}));
  });

  test('clear removes all stored keys', () async {
    await storage.writeJson('a', {'value': 1});
    await storage.writeJson('b', {'value': 2});

    await storage.clear();

    expect(storage.readJson('a'), isNull);
    expect(storage.readJson('b'), isNull);
  });
}
