import 'package:pet_care_simulator/features/expeditions/domain/entities/destinations.dart';
import 'package:pet_care_simulator/features/pets/domain/models/pet.dart';

class DestinationMapper {
  static Destination fromMap(Map<String, dynamic> map) {
    return Destination(
      id: map['id'] as String,
      name: map['name'] as String,
      hours: map['hours'] as int,
      minEnergy: map['minEnergy'] as int,
      energyCost: map['energyCost'] as int,
      minStage: PetStage.values.byName(map['minStage'] as String),
      coinMin: map['coinMin'] as int,
      coinMax: map['coinMax'] as int,
    );
  }
}