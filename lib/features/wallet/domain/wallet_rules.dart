class WalletRules {
  const WalletRules._();

  // Kondisi S0 (SRS bagian 3.3).
  static const int startingBalance = 100;

  // Jumlah transaksi terakhir yang tampil di layar Wallet (UI-04).
  static const int visibleTransactions = 20;
}