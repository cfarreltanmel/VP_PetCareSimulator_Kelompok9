import 'package:flutter/material.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.hour,
    required this.description,
    required this.amount,
  });

  final int hour;
  final String description;
  final int amount;

  // Tanda + untuk pemasukan; pengeluaran sudah membawa tanda minus.
  String get _signedAmount => amount > 0 ? '+$amount' : '$amount';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListTile(
      leading: Text('Jam $hour'),
      title: Text(
        description,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        _signedAmount,
        style: TextStyle(
          color: amount < 0 ? colors.error : colors.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}