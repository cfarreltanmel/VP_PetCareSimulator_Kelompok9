class Transaction {
  const Transaction({
    required this.hour,
    required this.amount,
    required this.description,
  });

  final int hour;
  final int amount; // positif = masuk, negatif = keluar
  final String description;

  Transaction copyWith({int? hour, int? amount, String? description}) =>
      Transaction(
        hour: hour ?? this.hour,
        amount: amount ?? this.amount,
        description: description ?? this.description,
      );
}