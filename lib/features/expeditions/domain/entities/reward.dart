class Reward {
  const Reward({required this.coins, this.itemId});

  final int coins;
  final String? itemId;


  Reward copyWith({int? coins, String? itemId, bool clearItem = false}) =>
      Reward(
        coins: coins ?? this.coins,
        itemId: clearItem ? null : (itemId ?? this.itemId),
      );
}