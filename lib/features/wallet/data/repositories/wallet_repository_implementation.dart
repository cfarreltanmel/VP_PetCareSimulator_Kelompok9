import 'dart:async';

import '../../../../core/services/storage_service.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../../domain/transaction.dart';
import '../../domain/wallet_rules.dart';

class WalletRepositoryImpl implements WalletRepository {
  WalletRepositoryImpl(this._storage) {
    final data = _storage.readJson(_storageKey);
    if (data != null) {
      final list = data['transactions'] as List<dynamic>;
      _log.addAll(list.map((e) => _fromJson(e as Map<String, dynamic>)));
    }
  }

  static const _storageKey = 'wallet';

  final StorageService _storage;
  final List<Transaction> _log = [];
  final _changes = StreamController<void>.broadcast();

  int get _balance =>
      WalletRules.startingBalance + _log.fold<int>(0, (s, t) => s + t.amount);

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
    await _storage.writeJson(_storageKey, {
      'transactions': _log.map(_toJson).toList(),
    });
    _changes.add(null);
  }

  static Map<String, dynamic> _toJson(Transaction t) => {
        'hour': t.hour,
        'amount': t.amount,
        'description': t.description,
      };

  static Transaction _fromJson(Map<String, dynamic> json) => Transaction(
        hour: json['hour'] as int,
        amount: json['amount'] as int,
        description: json['description'] as String,
      );
}