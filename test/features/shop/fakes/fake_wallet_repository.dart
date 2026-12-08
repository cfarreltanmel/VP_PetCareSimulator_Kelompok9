import 'dart:async';

import 'package:pet_care_simulator/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:pet_care_simulator/features/wallet/domain/transaction.dart';

class FakeWalletRepository implements WalletRepository {
  // Saldo awal S0 (SRS bagian 3.3).
  static const int startingBalance = 100;

  final List<Transaction> _log = [];
  final _changes = StreamController<void>.broadcast();

  int get _balance =>
      startingBalance + _log.fold(0, (sum, t) => sum + t.amount);

  // Transaksi terbaru di depan (FR-TKO-05).
  List<Transaction> get _newestFirst => _log.reversed.toList();

  @override
  Future<int> balance() async => _balance;

  @override
  Stream<int> watchBalance() async* {
    yield _balance;
    await for (final _ in _changes.stream) {
      yield _balance;
    }
  }

  @override
  Stream<List<Transaction>> watchTransactions() async* {
    yield _newestFirst;
    await for (final _ in _changes.stream) {
      yield _newestFirst;
    }
  }

  @override
  Future<void> record(Transaction transaction) async {
    _log.add(transaction);
    _changes.add(null);
  }
}