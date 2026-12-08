import 'dart:async';

import 'package:pet_care_simulator/features/time/domain/repositories/game_clock_repository.dart';

class FakeGameClockRepository extends GameClockRepository {
  FakeGameClockRepository([this._hour = 0]);

  int _hour;
  final _changes = StreamController<void>.broadcast();

  @override
  int get currentHour => _hour;

  @override
  Stream<int> watchHour() async* {
    yield _hour;
    await for (final _ in _changes.stream) {
      yield _hour;
    }
  }

  @override
  Future<void> incrementHour() async {
    _hour += 1;
    _changes.add(null);
  }

  /// Dipakai test untuk melompat ke jam tertentu.
  void setHour(int hour) {
    _hour = hour;
    _changes.add(null);
  }
}