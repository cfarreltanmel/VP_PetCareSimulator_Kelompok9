// Penolakan aturan toko. Pesan selalu sama dengan yang ada di SRS,
// karena ViewModel menampilkannya apa adanya di SnackBar.
class ShopException implements Exception {
  const ShopException(this.message);

  final String message;

  @override
  String toString() => message;
}