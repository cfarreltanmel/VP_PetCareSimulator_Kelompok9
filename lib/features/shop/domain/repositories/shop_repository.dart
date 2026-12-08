import '../item.dart';

abstract class ShopRepository {
  // Katalog dari server, sudah dikonversi ke Item.
  // Melempar error jika server gagal (diterjemahkan ViewModel, NFR-ARS-09).
  Future<List<Item>> fetchCatalog();

  // Kirim pembelian ke server. 
  // Koin dan inventaris diurus use-case.
  Future<void> purchase(String itemId, int quantity);
}