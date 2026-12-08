import 'package:flutter/material.dart';

import '../view_models/wallet_view_model.dart';
import '../widgets/balance_card.dart';
import '../widgets/transaction_tile.dart';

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
          final transactions = vm.recentTransactions;

          return Column(
            children: [
              BalanceCard(balance: vm.balance),
              const Divider(height: 1),
              Expanded(
                child: transactions.isEmpty
                    ? const Center(child: Text('Belum ada transaksi'))
                    : ListView.separated(
                        itemCount: transactions.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final t = transactions[index];
                          return TransactionTile(
                            hour: t.hour,
                            description: t.description,
                            amount: t.amount,
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}