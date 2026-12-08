import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../shop/domain/pricing_rules.dart';
import '../../../time/domain/repositories/game_clock_repository.dart';
import '../../../time/domain/rules/time_rules.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../../domain/transaction.dart';
import '../../domain/wallet_rules.dart';

class WalletViewModel extends ChangeNotifier {
  WalletViewModel({
    required WalletRepository wallet,
    required GameClockRepository clock,
  })  : _wallet = wallet,
        _clock = clock;

  final WalletRepository _wallet;
  final GameClockRepository _clock;

  StreamSubscription<int>? _balanceSub;
  StreamSubscription<int>? _hourSub;
  StreamSubscription<List<Transaction>>? _transactionsSub;

  int _balance = WalletRules.startingBalance;
  int _currentHour = TimeRules.initialHour;
  List<Transaction> _recent = [];
  bool _started = false;
  bool _disposed = false;

  int get balance => _balance;

  // Untuk app bar status (SRS 3.1): jam dan hari harus sama di semua layar.
  int get currentHour => _currentHour;
  int get currentDay => TimeRules.dayOf(_currentHour);
  bool get isMarketDay => currentDay == PricingRules.marketDay;

  // Maksimal 20 transaksi, terbaru di depan (UI-04).
  List<Transaction> get recentTransactions => List.unmodifiable(_recent);

  // Dipanggil sekali saat layar dibuka. Pemanggilan kedua diabaikan.
  void start() {
    if (_started) return;
    _started = true;

    _currentHour = _clock.currentHour;

    _balanceSub = _wallet.watchBalance().listen((value) {
      _balance = value;
      _notify();
    });

    _hourSub = _clock.watchHour().listen((hour) {
      _currentHour = hour;
      _notify();
    });

    _transactionsSub = _wallet.watchTransactions().listen((list) {
      _recent = list.take(WalletRules.visibleTransactions).toList();
      _notify();
    });
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _balanceSub?.cancel();
    _hourSub?.cancel();
    _transactionsSub?.cancel();
    super.dispose();
  }
}