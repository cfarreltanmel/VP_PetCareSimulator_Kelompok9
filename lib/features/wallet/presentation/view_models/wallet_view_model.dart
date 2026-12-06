import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/repositories/wallet_repository.dart';
import '../../domain/transaction.dart';
import '../../domain/wallet_rules.dart';

class WalletViewModel extends ChangeNotifier {
  WalletViewModel({required WalletRepository wallet}) : _wallet = wallet;

  final WalletRepository _wallet;

  StreamSubscription<int>? _balanceSub;
  StreamSubscription<List<Transaction>>? _transactionsSub;

  int _balance = WalletRules.startingBalance;
  List<Transaction> _recent = [];
  bool _started = false;
  bool _disposed = false;

  int get balance => _balance;

  /// Maksimal 20 transaksi, terbaru di depan (UI-04).
  List<Transaction> get recentTransactions => List.unmodifiable(_recent);

  /// Dipanggil sekali saat layar dibuka. Pemanggilan kedua diabaikan.
  void start() {
    if (_started) return;
    _started = true;

    _balanceSub = _wallet.watchBalance().listen((value) {
      _balance = value;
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
    _transactionsSub?.cancel();
    super.dispose();
  }
}