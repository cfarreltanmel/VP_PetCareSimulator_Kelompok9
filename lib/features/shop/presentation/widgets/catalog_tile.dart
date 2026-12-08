import 'package:flutter/material.dart';

class CatalogTile extends StatelessWidget {
  const CatalogTile({
    super.key,
    required this.name,
    required this.subtitle,
    required this.priceLabel,
    required this.onBuy,
  });

  final String name;
  final String subtitle;
  final String priceLabel;
  final VoidCallback? onBuy; // null = tombol nonaktif

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(priceLabel),
                ElevatedButton(onPressed: onBuy, child: const Text('Buy')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}