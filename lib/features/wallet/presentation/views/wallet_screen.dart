import 'package:flutter/material.dart';

import '../../domain/transaction.dart';
import '../view_models/wallet_view_model.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key, required this.viewModel});

  final WalletViewModel viewModel;

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.start();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;

    return Scaffold(
      appBar: AppBar(title: const Text('Dompet')),
      body: ListenableBuilder(
        listenable: vm,
        builder: (context, _) {
          return Column(
            children: [
              _balanceCard(vm.balance),
              const Divider(height: 1),
              Expanded(child: _transactionList(vm.recentTransactions)),
            ],
          );
        },
      ),
    );
  }

  Widget _balanceCard(int balance) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Text('Saldo', style: TextStyle(fontSize: 16)),
          const Spacer(),
          Text(
            '$balance koin',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _transactionList(List<Transaction> transactions) {
    if (transactions.isEmpty) {
      return const Center(child: Text('Belum ada transaksi'));
    }

    return ListView.separated(
      itemCount: transactions.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final t = transactions[index];
        return ListTile(
          leading: Text('Hour ${t.hour}'),
          title: Text(t.description),
          trailing: Text(
            _signed(t.amount),
            style: TextStyle(
              color: t.amount < 0 ? Colors.red : Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      },
    );
  }

  // Tanda + untuk pemasukan, dan − (minus) untuk pengeluaran.
  String _signed(int amount) => amount > 0 ? '+$amount' : '$amount';
}