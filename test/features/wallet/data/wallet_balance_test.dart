import 'package:flutter_test/flutter_test.dart';
import 'package:pet_care_simulator/core/services/storage_service.dart';
import 'package:pet_care_simulator/features/wallet/data/repositories/wallet_repository_implementation.dart';
import 'package:pet_care_simulator/features/wallet/domain/transaction.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('TC-23: saldo sama dengan 100 + jumlah semua transaksi', () async {
    final storage = StorageService(await SharedPreferences.getInstance());
    final wallet = WalletRepositoryImpl(storage);

    await wallet.record(const Transaction(hour: 0, amount: -30, description: 'Beli Biskuit ×3'));
    await wallet.record(const Transaction(hour: 24, amount: 20, description: 'Uang saku'));
    await wallet.record(const Transaction(hour: 25, amount: 5, description: 'Jual Biskuit'));

    final history = await wallet.watchTransactions().first;
    final sum = history.fold<int>(0, (s, t) => s + t.amount);

    expect(await wallet.balance(), 100 + sum);
    expect(await wallet.balance(), 95);
  });

  test('TC-25: saldo dan riwayat bertahan setelah repository dibuka ulang', () async {
    final storage = StorageService(await SharedPreferences.getInstance());
    await WalletRepositoryImpl(storage).record(
      const Transaction(hour: 0, amount: -30, description: 'Beli Biskuit ×3'),
    );

    final reopened = WalletRepositoryImpl(
      StorageService(await SharedPreferences.getInstance()),
    );

    expect(await reopened.balance(), 70);
    expect((await reopened.watchTransactions().first).single.description, 'Beli Biskuit ×3');
  });
}