import 'package:flutter/material.dart';

import 'package:pet_care_simulator/features/pets/domain/models/pet.dart';

class ExpeditionPetSelector extends StatelessWidget {
  const ExpeditionPetSelector({
    super.key,
    required this.pets,
    required this.selectedPetId,
    required this.onSelect,
  });

  final List<Pet> pets;
  final String? selectedPetId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    if (pets.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Belum ada peliharaan yang bisa diberangkatkan.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final pet in pets)
          ChoiceChip(
            label: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 200),
              child: Text(
                '${pet.name} (${pet.stage.label} • ${pet.status.label} • E:${pet.energy})',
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