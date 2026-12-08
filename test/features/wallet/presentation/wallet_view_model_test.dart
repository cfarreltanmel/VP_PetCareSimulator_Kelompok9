import 'package:flutter_test/flutter_test.dart';
import 'package:pet_care_simulator/features/wallet/domain/transaction.dart';
import 'package:pet_care_simulator/features/wallet/presentation/view_models/wallet_view_model.dart';
import '../../shop/fakes/fake_game_clock_repository.dart';

import '../../shop/fakes/fake_wallet_repository.dart';

void main() {
  test('UI-04: hanya 20 transaksi terakhir tampil, terbaru di depan', () async {
    final wallet = FakeWalletRepository();
    for (var i = 0; i < 25; i++) {
      await wallet.record(Transaction(hour: i, amount: 1, description: 'T$i'));
    }

    final vm = WalletViewModel(wallet: wallet, clock: FakeGameClockRepository())
  ..start();
    await Future<void>.delayed(Duration.zero);

    expect(vm.balance, 125);
    expect(vm.recentTransactions.length, 20);
    expect(vm.recentTransactions.first.description, 'T24');
    expect(vm.recentTransactions.last.description, 'T5');

    vm.dispose();
  });
}