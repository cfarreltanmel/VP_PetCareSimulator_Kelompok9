import 'dart:async';
import 'package:flutter/foundation.dart';

import 'package:pet_care_simulator/features/achievements/domain/entities/achievment.dart';
import 'package:pet_care_simulator/features/achievements/domain/repositories/achievment_repository.dart';

class AchievementViewModel extends ChangeNotifier {
  AchievementViewModel({required AchievementRepository achievements})
      : _achievements = achievements,
        _items = achievements.achievements {
    _subs = [
      _achievements.watchAchievements().listen((list) {
        _items = list;
        notifyListeners();
      }),
      _achievements.watchUnlocked().listen((a) {
        _banners.add(a);
        notifyListeners();
      }),
    ];
  }

  final AchievementRepository _achievements;
  late final List<StreamSubscription<dynamic>> _subs;
  List<Achievement> _items;
  final List<Achievement> _banners = [];
  bool _disposed = false;

  List<Achievement> get achievements => _items;

  /// Banner yang sedang tampil (UI-07), `null` bila antrean kosong.
  Achievement? get banner => _banners.isEmpty ? null : _banners.first;

  /// Dipanggil View setelah banner tampil beberapa detik atau di-tap.
  void dismissBanner() {
    if (_banners.isEmpty) return;
    _banners.removeAt(0);
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}