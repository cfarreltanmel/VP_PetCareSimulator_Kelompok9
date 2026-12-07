import 'package:flutter/material.dart';

import '../../domain/inventory_entry.dart';
import '../../domain/item.dart';
import '../view_models/shop_view_model.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key, required this.viewModel});

  final ShopViewModel viewModel;

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_showPendingMessage);
    widget.viewModel.start();
  }

  @override
  void didUpdateWidget(covariant ShopScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel != widget.viewModel) {
      oldWidget.viewModel.removeListener(_showPendingMessage);
      widget.viewModel.addListener(_showPendingMessage);
      widget.viewModel.start();
    }
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_showPendingMessage);
    super.dispose();
  }

  // Menampilkan pesan penolakan satu kali sebagai SnackBar (SRS bagian 3.1).
  void _showPendingMessage() {
    final message = widget.viewModel.takeMessage();
    if (message == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;

    return Scaffold(
      appBar: AppBar(title: const Text('Toko')),
      body: ListenableBuilder(
        listenable: vm,
        builder: (context, _) {
          return Column(
            children: [
              if (vm.isBusy) const LinearProgressIndicator(),
              Expanded(child: _catalogSection(vm)),
              const Divider(height: 1),
              Expanded(child: _inventorySection(vm)),
            ],
          );
        },
      ),
    );
  }

  Widget _catalogSection(ShopViewModel vm) {
    if (vm.isLoadingCatalog) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.catalogError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(vm.catalogError!),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: vm.isBusy ? null : () => vm.loadCatalog(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return ListView(
      children: [
        ListTile(
          title: const Text('Jumlah'),
          trailing: DropdownButton<int>(
            value: vm.quantity,
            items: [
              for (var i = 1; i <= 5; i++)
                DropdownMenuItem(value: i, child: Text('$i')),
            ],
            onChanged: (value) {
              if (value != null) vm.setQuantity(value);
            },
          ),
        ),
        for (final item in vm.catalog) _catalogTile(vm, item),
      ],
    );
  }

  Widget _catalogTile(ShopViewModel vm, Item item) {
    return ListTile(
      title: Text(item.name),
      subtitle: Text(_typeLabel(item.type)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${vm.priceOf(item)} koin'),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: vm.isBusy ? null : () => vm.buy(item),
            child: const Text('Buy'),
          ),
        ],
      ),
    );
  }

  Widget _inventorySection(ShopViewModel vm) {
    final entries = vm.inventory;

    return ListView(
      children: [
        ListTile(
          title: const Text('Tas'),
          trailing: Text('${vm.usedSlots}/${vm.capacity}'),
        ),
        if (entries.isEmpty)
          const ListTile(title: Text('Tas kosong')),
        for (final entry in entries) _inventoryTile(vm, entry),
      ],
    );
  }

  Widget _inventoryTile(ShopViewModel vm, InventoryEntry entry) {
    final item = vm.itemById(entry.itemId);

    return ListTile(
      title: Text(item?.name ?? entry.itemId),
      subtitle: Text('x${entry.quantity}'),
      trailing: ElevatedButton(
        // Jual butuh data katalog. Tanpa katalog, tombol dinonaktifkan.
        onPressed: (item == null || vm.isBusy) ? null : () => vm.sell(item),
        child: const Text('Sell'),
      ),
    );
  }

  String _typeLabel(ItemType type) => switch (type) {
        ItemType.food => 'Makanan',
        ItemType.medicine => 'Obat',
        ItemType.supplement => 'Suplemen',
        ItemType.toy => 'Mainan',
      };
}