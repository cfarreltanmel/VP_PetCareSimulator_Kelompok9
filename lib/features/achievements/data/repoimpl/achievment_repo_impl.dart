import 'dart:async';
import 'package:pet_care_simulator/core/services/storage_service.dart';
import 'package:pet_care_simulator/features/achievements/domain/entities/achievment.dart';
import 'package:pet_care_simulator/features/achievements/domain/repositories/achievment_repository.dart';
import 'package:pet_care_simulator/features/achievements/domain/rules/achievment_rules.dart';

class AchievementRepositoryImpl implements AchievementRepository {
  AchievementRepositoryImpl(this._storage) {
    final data = _storage.readJson(_storageKey);
    final raw = data?['unlocked'] as Map<String, dynamic>? ?? const {};
    for (final e in raw.entries) {
      _unlockedHours[e.key] = e.value as int;
    }
  }

  static const _storageKey = 'achievements'; // unik, tidak bentrok dengan A dan B

  final StorageService _storage;
  final Map<String, int> _unlockedHours = {};
  final _changes = StreamController<void>.broadcast();
  final _unlocks = StreamController<Achievement>.broadcast();

  Achievement _withState(Achievement a) {
    final hour = _unlockedHours[a.id];
    return hour == null ? a : a.copyWith(unlockedHour: hour);
  }

  @override
  List<Achievement> get achievements =>
      [for (final a in AchievementRules.all) _withState(a)];

  @override
  Stream<List<Achievement>> watchAchievements() async* {
    yield achievements;
    await for (final _ in _changes.stream) {
      yield achievements;
    }
  }

  @override
  Stream<Achievement> watchUnlocked() => _unlocks.stream;

  @override
  Future<Achievement?> unlock(String id, int hour) async {
    // Cek dan tandai SINKRON sebelum await pertama: dua evaluasi yang
    // berjalan bersamaan tidak mungkin sama-sama lolos (FR-PCP-01).
    if (_unlockedHours.containsKey(id)) return null;
    final matches = AchievementRules.all.where((a) => a.id == id);
    if (matches.isEmpty) throw ArgumentError('Achievement tidak dikenal: $id');
    _unlockedHours[id] = hour;

    await _storage.writeJson(_storageKey, {'unlocked': _unlockedHours});
    final unlocked = _withState(matches.first);
    if (!_changes.isClosed) _changes.add(null);
    if (!_unlocks.isClosed) _unlocks.add(unlocked);
    return unlocked;
  }

  void dispose() {
    _changes.close();
    _unlocks.close();
  }
}