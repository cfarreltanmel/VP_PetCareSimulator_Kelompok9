enum ItemType { food, medicine, supplement, toy }

class Item {
  const Item({
    required this.id,
    required this.name,
    required this.price,
    required this.type,
  });

  final String id;
  final String name;
  final int price;
  final ItemType type;

  Item copyWith({String? id, String? name, int? price, ItemType? type}) =>
      Item(
        id: id ?? this.id,
        name: name ?? this.name,
        price: price ?? this.price,
        type: type ?? this.type,
      );
}