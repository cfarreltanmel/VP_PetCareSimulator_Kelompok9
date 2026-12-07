import 'package:flutter/material.dart';

import '../../domain/models/pet.dart';

class PetSelector extends StatelessWidget {
  const PetSelector({
    super.key,
    required this.pets,
    required this.selectedPetId,
    required this.onSelect,
  });

  final List<Pet> pets;
  final String selectedPetId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final pet in pets)
          ChoiceChip(
            label: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 200),
              child: Text(
                '${pet.name} (${pet.stage.label})',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            selected: pet.id == selectedPetId,
            onSelected: (_) => onSelect(pet.id),
          ),
      ],
    );
  }
}
