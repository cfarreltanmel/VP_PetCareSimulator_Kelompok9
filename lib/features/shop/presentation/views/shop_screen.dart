import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../domain/item.dart';
import '../view_models/shop_view_model.dart';
import '../widgets/catalog_section.dart';
import '../widgets/catalog_tile.dart';
import '../widgets/inventory_section.dart';
import '../widgets/inventory_tile.dart';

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

  // Menampilkan pesan penolakan satu kali sebagai SnackBar (SRS 3.1).
  // Jika dipanggil saat fase build/layout, tunda sampai frame selesai.
  void _showPendingMessage() {
    if (!mounted) return;
    if (WidgetsBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showPendingMessage());
      return;
    }
    final message = widget.viewModel.takeMessage();
    if (message == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;

    // Tanpa Scaffold sendiri: MainShellScreen sudah menyediakannya.
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        return Column(
          children: [
            if (vm.isBusy) const LinearProgressIndicator(),
            Expanded(
              child: CatalogSection(
                isLoading: vm.isLoadingCatalog,
                error: vm.catalogError,
                isBusy: vm.isBusy,
                quantity: vm.quantity,
                quantityOptions: vm.quantityOptions,
                onQuantityChanged: vm.setQuantity,
                onRetry: vm.loadCatalog,
                tiles: [
                  for (final item in vm.catalog)
                    CatalogTile(
                      name: item.name,
                      // UI-03: nama, harga, efek
                      subtitle: '${_typeLabel(item.type)} · ${vm.effectOf(item)}',
                      priceLabel: '${vm.priceOf(item)} koin',
                      onBuy: vm.isBusy ? null : () => vm.buy(item),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: InventorySection(
                usedSlots: vm.usedSlots,
                capacity: vm.capacity,
                tiles: [
                  for (final entry in vm.inventory)
                    _inventoryTile(vm, entry.itemId, entry.quantity),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _inventoryTile(ShopViewModel vm, String itemId, int quantity) {
    final item = vm.itemById(itemId);
    return InventoryTile(
      name: item?.name ?? itemId,
      quantity: quantity,
      // Jual butuh data katalog. Tanpa katalog, tombol dinonaktifkan.
      onSell: (item == null || vm.isBusy) ? null : () => vm.sell(item),
    );
  }

  String _typeLabel(ItemType type) => switch (type) {
        ItemType.food => 'Makanan',
        ItemType.medicine => 'Obat',
        ItemType.supplement => 'Suplemen',
        ItemType.toy => 'Mainan',
      };
}