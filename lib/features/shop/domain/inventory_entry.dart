class InventoryEntry {
  const InventoryEntry({required this.itemId, required this.quantity});

  final String itemId;
  final int quantity;

  InventoryEntry copyWith({int? quantity}) =>
      InventoryEntry(itemId: itemId, quantity: quantity ?? this.quantity);
}