import '../inventory_entry.dart';

abstract class InventoryRepository {
  // Isi tas. Stream ini mengirim nilai baru setiap tas berubah.
  // Dipakai layar Shop (UI-03).
  Stream<List<InventoryEntry>> watchInventory();

  // Jumlah satu jenis item. Dipakai FeedPetUseCase (modul A).
  Future<int> quantityOf(String itemId);

  // Total semua item, termasuk Bola. Dipakai cek "Tas penuh" (maks 10).
  Future<int> totalCount();

  // Tambah item. Dipakai BuyItemUseCase dan ClaimRewardUseCase (modul C).
  Future<void> add(String itemId, int quantity);

  // Kurangi item. Dipakai FeedPetUseCase (A) dan SellItemUseCase.
  // Melempar error jika stok tidak cukup. Pengecekan dilakukan use-case lebih dulu, jadi error ini hanya jaga-jaga.
  Future<void> remove(String itemId, int quantity);
}