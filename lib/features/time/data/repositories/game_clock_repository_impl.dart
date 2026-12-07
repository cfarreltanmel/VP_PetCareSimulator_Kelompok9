import 'dart:async';

import '../../../../core/services/storage_service.dart';
import '../../domain/repositories/game_clock_repository.dart';
import '../../domain/rules/time_rules.dart';

class GameClockRepositoryImpl extends GameClockRepository {
  GameClockRepositoryImpl(this._storage) {
    final data = _storage.readJson(_storageKey);
    if (data != null && data['hour'] is int) {
      _currentHour = data['hour'] as int;
    }
  }

  static const _storageKey = 'game_clock';

  final StorageService _storage;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  int _currentHour = TimeRules.initialHour;

  @override
  int get currentHour => _currentHour;

  @override
  Stream<int> watchHour() async* {
    yield _currentHour;
    await for (final _ in _changes.stream) {
      yield _currentHour;
    }
  }

  @override
  Future<void> incrementHour() async {
    _currentHour += 1;
    await _storage.writeJson(_storageKey, {'hour': _currentHour});
    if (!_changes.isClosed) {
      _changes.add(null);
    }
  }

  void dispose() {
    _changes.close();
  }
}
