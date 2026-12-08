import 'package:flutter/material.dart';

class InventorySection extends StatelessWidget {
  const InventorySection({
    super.key,
    required this.usedSlots,
    required this.capacity,
    required this.tiles,
  });

  final int usedSlots;
  final int capacity;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        ListTile(
          title: const Text('Tas'),
          trailing: Text('$usedSlots/$capacity'),
        ),
        if (tiles.isEmpty) const ListTile(title: Text('Tas kosong')),
        ...tiles,
      ],
    );
  }
}