import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/inventory_entry.dart';
import '../../domain/item.dart';
import '../../domain/pricing_rules.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../../domain/repositories/shop_repository.dart';
import '../../domain/shop_exception.dart';
import '../../domain/use_cases/buy_item_use_case.dart';
import '../../domain/use_cases/sell_item_use_case.dart';

class ShopViewModel extends ChangeNotifier {
  ShopViewModel({
    required ShopRepository shop,
    required InventoryRepository inventory,
    required BuyItemUseCase buyItem,
    required SellItemUseCase sellItem,
    required int Function() currentHour,
  })  : _shop = shop,
        _inventoryRepo = inventory,
        _buyItem = buyItem,
        _sellItem = sellItem,
        _currentHour = currentHour;

  final ShopRepository _shop;
  final InventoryRepository _inventoryRepo;
  final BuyItemUseCase _buyItem;
  final SellItemUseCase _sellItem;

  /// Jam saat ini. Sementara diisi dari luar (misalnya () => 0).
  /// Nanti diganti dengan GameClockRepository milik modul A.
  final int Function() _currentHour;

  List<Item> _catalog = [];
  List<InventoryEntry> _inventory = [];
  StreamSubscription<List<InventoryEntry>>? _inventorySub;

  bool _loadingCatalog = false;
  String? _catalogError;

  /// True selama ada aksi yang belum selesai (beli atau jual).
  /// Dipakai untuk menonaktifkan tombol dan mencegah pengiriman ganda (TC-26).
  bool _busy = false;

  int _quantity = 1;

  /// Pesan penolakan untuk SnackBar. Diambil satu kali oleh View.
  String? _message;

  bool _disposed = false;

  // ---------- Getter untuk View ----------

  List<Item> get catalog => List.unmodifiable(_catalog);
  List<InventoryEntry> get inventory => List.unmodifiable(_inventory);
  bool get isLoadingCatalog => _loadingCatalog;
  String? get catalogError => _catalogError;
  bool get isBusy => _busy;
  int get quantity => _quantity;
  int get usedSlots => _inventory.fold<int>(0, (s, e) => s + e.quantity);
  int get capacity => PricingRules.maxInventorySlots;

  // Harga yang tampil dan yang dibayar. Sama karena memakai rumus yang sama (TW-08).
  int priceOf(Item item) => PricingRules.priceAt(item, _currentHour());

  // Mencari item katalog berdasarkan id, dipakai untuk menampilkan nama di inventaris.
  Item? itemById(String id) {
    for (final item in _catalog) {
      if (item.id == id) return item;
    }
    return null;
  }

  // Mengambil pesan lalu menghapusnya, agar SnackBar tidak muncul dua kali.
  String? takeMessage() {
    final m = _message;
    _message = null;
    return m;
  }

  // Dipanggil sekali saat layar dibuka.
  void start() {
    _inventorySub ??= _inventoryRepo.watchInventory().listen((entries) {
      _inventory = entries;
      _notify();
    });
    loadCatalog();
  }

  // Dipakai saat layar dibuka dan saat tombol Retry ditekan (FR-TKO-01).
  Future<void> loadCatalog() async {
    if (_loadingCatalog) return;
    _loadingCatalog = true;
    _catalogError = null;
    _notify();

    try {
      _catalog = await _shop.fetchCatalog();
    } catch (_) {
      // Error dari service tidak boleh sampai ke View (NFR-ARS-09).
      _catalogError = 'Toko tidak bisa dibuka, coba lagi';
    } finally {
      _loadingCatalog = false;
      _notify();
    }
  }

  // Jumlah untuk pembelian, dibatasi 1 sampai 5 (UI-03).
  void setQuantity(int value) {
    _quantity = value.clamp(1, 5);
    _notify();
  }

  Future<void> buy(Item item) async {
    // Flag diset sebelum await pertama. Pemanggilan kedua langsung keluar (TC-26).
    if (_busy) return;
    _setBusy(true);

    try {
      await _buyItem(item: item, quantity: _quantity, hour: _currentHour());
    } on ShopException catch (e) {
      _message = e.message;
    } catch (_) {
      _message = 'Toko sedang sibuk, coba lagi';
    } finally {
      _setBusy(false);
    }
  }

  Future<void> sell(Item item) async {
    if (_busy) return;
    _setBusy(true);

    try {
      await _sellItem(item: item, hour: _currentHour());
    } on ShopException catch (e) {
      _message = e.message;
    } catch (_) {
      _message = 'Terjadi kesalahan, coba lagi';
    } finally {
      _setBusy(false);
    }
  }

  void _setBusy(bool value) {
    _busy = value;
    _notify();
  }

  // Mencegah notifyListeners setelah dispose, karena stream bisa masih berjalan.
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _inventorySub?.cancel();
    super.dispose();
  }
}