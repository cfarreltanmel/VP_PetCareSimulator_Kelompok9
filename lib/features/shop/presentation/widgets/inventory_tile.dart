import 'package:flutter/material.dart';

class InventoryTile extends StatelessWidget {
  const InventoryTile({
    super.key,
    required this.name,
    required this.quantity,
    required this.onSell,
  });

  final String name;
  final int quantity;
  final VoidCallback? onSell; // null = tombol nonaktif

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '$name  x$quantity',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(onPressed: onSell, child: const Text('Sell')),
          ],
        ),
      ),
    );
  }
}