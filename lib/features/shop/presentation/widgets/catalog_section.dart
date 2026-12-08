import 'package:flutter/material.dart';

class CatalogSection extends StatelessWidget {
  const CatalogSection({
    super.key,
    required this.isLoading,
    required this.error,
    required this.isBusy,
    required this.quantity,
    required this.quantityOptions,
    required this.onQuantityChanged,
    required this.onRetry,
    required this.tiles,
  });

  final bool isLoading;
  final String? error;
  final bool isBusy;
  final int quantity;
  final List<int> quantityOptions;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onRetry;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(error!, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: isBusy ? null : onRetry,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      children: [
        ListTile(
          title: const Text('Jumlah'),
          trailing: DropdownButton<int>(
            value: quantity,
            items: [
              for (final q in quantityOptions)
                DropdownMenuItem(value: q, child: Text('$q')),
            ],
            onChanged: isBusy
                ? null
                : (value) {
                    if (value != null) onQuantityChanged(value);
                  },
          ),
        ),
        ...tiles,
      ],
    );
  }
}