import '../transaction.dart';

abstract class WalletRepository {
  // Saldo sekarang, untuk dihitung oleh use-case.
  Future<int> balance();

  // Saldo untuk ditampilkan di layar. Selalu ter-update.
  Stream<int> watchBalance();

  // Riwayat transaksi, terbaru di depan (UI-04).
  Stream<List<Transaction>> watchTransactions();

  // Catat satu perubahan koin. Aturan saldo negatif (FR-TKO-07) dicek di use-case, bukan di sini.
  Future<void> record(Transaction transaction);
}