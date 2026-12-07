import '../rules/pet_rules.dart';

enum PetStatus {
  sakit('Sakit'),
  lapar('Lapar'),
  lelah('Lelah'),
  sehat('Sehat');

  const PetStatus(this.label);

  final String label;
}

enum PetStage {
  bayi('Bayi', PetRules.babyPlayCoins),
  remaja('Remaja', PetRules.teenPlayCoins),
  dewasa('Dewasa', PetRules.adultPlayCoins);

  const PetStage(this.label, this.playCoins);

  final String label;
  final int playCoins;
}

class Pet {
  Pet({
    required this.id,
    required this.name,
    required int hunger,
    required int happiness,
    required int energy,
    required this.age,
    required this.carePoints,
    this.sickHours = PetRules.initialSickHours,
    this.lastVitaminDay,
  }) : hunger = PetRules.clampStat(hunger),
       happiness = PetRules.clampStat(happiness),
       energy = PetRules.clampStat(energy);

  factory Pet.initial({required String id, required String name}) {
    return Pet(
      id: id,
      name: name,
      hunger: PetRules.initialHunger,
      happiness: PetRules.initialHappiness,
      energy: PetRules.initialEnergy,
      age: PetRules.initialAge,
      carePoints: PetRules.initialCarePoints,
    );
  }

  final String id;
  final String name;
  final int hunger;
  final int happiness;
  final int energy;
  final int age;
  final int carePoints;
  final int sickHours;
  final int? lastVitaminDay;

  PetStatus get status {
    if (hunger >= PetRules.sickHungerThreshold ||
        happiness <= PetRules.sickHappinessThreshold) {
      return PetStatus.sakit;
    }
    if (hunger >= PetRules.hungryHungerThreshold) {
      return PetStatus.lapar;
    }
    if (energy <= PetRules.tiredEnergyThreshold) {
      return PetStatus.lelah;
    }
    return PetStatus.sehat;
  }

  PetStage get stage {
    if (age >= PetRules.adultMinAge &&
        carePoints >= PetRules.adultMinCarePoints) {
      return PetStage.dewasa;
    }
    if (age >= PetRules.teenMinAge) {
      return PetStage.remaja;
    }
    return PetStage.bayi;
  }

  Pet copyWith({
    String? id,
    String? name,
    int? hunger,
    int? happiness,
    int? energy,
    int? age,
    int? carePoints,
    int? sickHours,
    int? lastVitaminDay,
    bool clearLastVitaminDay = false,
  }) {
    return Pet(
      id: id ?? this.id,
      name: name ?? this.name,
      hunger: hunger ?? this.hunger,
      happiness: happiness ?? this.happiness,
      energy: energy ?? this.energy,
      age: age ?? this.age,
      carePoints: carePoints ?? this.carePoints,
      sickHours: sickHours ?? this.sickHours,
      lastVitaminDay: clearLastVitaminDay
          ? null
          : (lastVitaminDay ?? this.lastVitaminDay),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Pet &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          hunger == other.hunger &&
          happiness == other.happiness &&
          energy == other.energy &&
          age == other.age &&
          carePoints == other.carePoints &&
          sickHours == other.sickHours &&
          lastVitaminDay == other.lastVitaminDay;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    hunger,
    happiness,
    energy,
    age,
    carePoints,
    sickHours,
    lastVitaminDay,
  );

  @override
  String toString() =>
      'Pet(id: $id, name: $name, hunger: $hunger, happiness: $happiness, '
      'energy: $energy, age: $age, carePoints: $carePoints, '
      'sickHours: $sickHours, lastVitaminDay: $lastVitaminDay)';
}
