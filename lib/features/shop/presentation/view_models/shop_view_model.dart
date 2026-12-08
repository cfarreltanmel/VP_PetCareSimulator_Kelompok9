import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../pets/domain/rules/pet_rules.dart';
import '../../../time/domain/repositories/game_clock_repository.dart';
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
    required GameClockRepository clock,
    required BuyItemUseCase buyItem,
    required SellItemUseCase sellItem,
  })  : _shop = shop,
        _inventoryRepo = inventory,
        _clock = clock,
        _buyItem = buyItem,
        _sellItem = sellItem;

  final ShopRepository _shop;
  final InventoryRepository _inventoryRepo;
  final GameClockRepository _clock;
  final BuyItemUseCase _buyItem;
  final SellItemUseCase _sellItem;

  List<Item> _catalog = [];
  List<InventoryEntry> _inventory = [];
  StreamSubscription<List<InventoryEntry>>? _inventorySub;
  StreamSubscription<int>? _clockSub;

  // Jam saat ini, diikuti lewat stream jam dari modul A (TW-08 live).
  int _hour = 0;

  bool _loadingCatalog = false;
  String? _catalogError;

  // True selama ada aksi yang belum selesai (beli atau jual).
  bool _busy = false;

  int _quantity = 1;

  // Pesan penolakan untuk SnackBar. Diambil satu kali oleh View.
  String? _message;

  bool _disposed = false;

  int get hour => _hour;
  List<Item> get catalog => List.unmodifiable(_catalog);
  List<InventoryEntry> get inventory => List.unmodifiable(_inventory);
  bool get isLoadingCatalog => _loadingCatalog;
  String? get catalogError => _catalogError;
  bool get isBusy => _busy;
  int get quantity => _quantity;
  int get minQuantity => PricingRules.minBuyQuantity;
  int get maxQuantity => PricingRules.maxBuyQuantity;
  List<int> get quantityOptions => [
      for (var i = PricingRules.minBuyQuantity;
          i <= PricingRules.maxBuyQuantity;
          i++)
        i,
    ];
  int get usedSlots => _inventory.fold<int>(0, (s, e) => s + e.quantity);
  int get capacity => PricingRules.maxInventorySlots;

  // Harga yang tampil dan yang dibayar. Memakai jam yang sama (TW-08).
  int priceOf(Item item) => PricingRules.priceAt(item, _hour);

  // Efek item untuk UI-03. Angkanya diambil dari PetRules (modul A), jadi tidak ada angka yang diketik ulang di sini (NFR-ARS-10).
  String effectOf(Item item) => switch (item.id) {
        PetRules.biskuitId => 'Hunger ${_signed(PetRules.biskuitHungerDelta)}',
        PetRules.ikanId => 'Hunger ${_signed(PetRules.ikanHungerDelta)}',
        PetRules.obatId =>
          'Hunger ${_signed(PetRules.obatHungerDelta)}, '
              'Happiness ${_signed(PetRules.obatHappinessDelta)}',
        PetRules.vitaminId => 'Energy ${_signed(PetRules.vitaminEnergyDelta)}',
        PetRules.bolaId =>
          'Main: Happiness ${_signed(PetRules.playHappinessGainWithBola)}',
        _ => '',
      };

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
    _hour = _clock.currentHour;
    _clockSub ??= _clock.watchHour().listen((hour) {
      _hour = hour;
      _notify();
    });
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
      _catalogError = 'Toko tidak bisa dibuka, coba lagi';
    } finally {
      _loadingCatalog = false;
      _notify();
    }
  }

  void setQuantity(int value) {
    _quantity = value.clamp(1, 5);
    _notify();
  }

  Future<void> buy(Item item) async {
    if (_busy) return;
    _setBusy(true);

    try {
      await _buyItem(item: item, quantity: _quantity, hour: _hour);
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
      await _sellItem(item: item, hour: _hour);
    } on ShopException catch (e) {
      _message = e.message;
    } catch (_) {
      _message = 'Terjadi kesalahan, coba lagi';
    } finally {
      _setBusy(false);
    }
  }

  static String _signed(int value) =>
      value > 0 ? '+$value' : '−${value.abs()}';

  void _setBusy(bool value) {
    _busy = value;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _clockSub?.cancel();
    _inventorySub?.cancel();
    super.dispose();
  }
}