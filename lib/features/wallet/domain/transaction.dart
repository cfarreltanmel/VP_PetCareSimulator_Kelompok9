class Transaction {
  const Transaction({
    required this.hour,
    required this.amount,
    required this.description,
  });

  final int hour;
  final int amount; // positif = masuk, negatif = keluar
  final String description;
}