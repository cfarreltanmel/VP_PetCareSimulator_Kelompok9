import 'dart:async';

import '../../../../core/services/storage_service.dart';
import '../../domain/models/pet.dart';
import '../../domain/repositories/pet_repository.dart';
import '../../domain/rules/pet_rules.dart';

class PetRepositoryImpl implements PetRepository {
  PetRepositoryImpl(this._storage) {
    final data = _storage.readJson(_storageKey);
    if (data != null) {
      final rawPets = data['pets'] as List<dynamic>? ?? const [];
      _pets.addAll(rawPets.map((e) => _fromJson(e as Map<String, dynamic>)));
      _hasInitializedFirstPet =
          data['hasInitializedFirstPet'] as bool? ?? _pets.isNotEmpty;
    }
  }

  static const _storageKey = 'pets';

  final StorageService _storage;
  final List<Pet> _pets = [];
  bool _hasInitializedFirstPet = false;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  List<Pet> get pets => List.unmodifiable(_pets);

  @override
  bool get hasInitializedFirstPet => _hasInitializedFirstPet;

  @override
  Stream<List<Pet>> watchPets() async* {
    yield pets;
    await for (final _ in _changes.stream) {
      yield pets;
    }
  }

  @override
  Pet? findById(String id) {
    for (final pet in _pets) {
      if (pet.id == id) return pet;
    }
    return null;
  }

  @override
  bool hasPetNamed(String name) {
    final normalized = name.trim().toLowerCase();
    return _pets.any((pet) => pet.name.trim().toLowerCase() == normalized);
  }

  @override
  Future<void> addPet(Pet pet) async {
    _pets.add(pet);
    _hasInitializedFirstPet = true;
    await _persistAndNotify();
  }

  @override
  Future<void> updatePet(Pet pet) async {
    final index = _pets.indexWhere((existing) => existing.id == pet.id);
    if (index == -1) {
      throw StateError('Pet ${pet.id} not found');
    }
    _pets[index] = pet;
    await _persistAndNotify();
  }

  @override
  Future<void> updateAllPets(List<Pet> pets) async {
    _pets
      ..clear()
      ..addAll(pets);
    await _persistAndNotify();
  }

  @override
  Future<void> removePet(String petId) async {
    _pets.removeWhere((pet) => pet.id == petId);

    await _persistAndNotify();
  }

  Future<void> _persistAndNotify() async {
    await _storage.writeJson(_storageKey, {
      'hasInitializedFirstPet': _hasInitializedFirstPet,
      'pets': _pets.map(_toJson).toList(),
    });
    if (!_changes.isClosed) {
      _changes.add(null);
    }
  }

  static Map<String, dynamic> _toJson(Pet pet) => {
    'id': pet.id,
    'name': pet.name,
    'hunger': pet.hunger,
    'happiness': pet.happiness,
    'energy': pet.energy,
    'age': pet.age,
    'carePoints': pet.carePoints,
    'sickHours': pet.sickHours,
    'lastVitaminDay': pet.lastVitaminDay,
  };

  static Pet _fromJson(Map<String, dynamic> json) => Pet(
    id: json['id'] as String,
    name: json['name'] as String,
    hunger: json['hunger'] as int,
    happiness: json['happiness'] as int,
    energy: json['energy'] as int,
    age: json['age'] as int,
    carePoints: json['carePoints'] as int,
    sickHours: json['sickHours'] as int? ?? PetRules.initialSickHours,
    lastVitaminDay: json['lastVitaminDay'] as int?,
  );

  void dispose() {
    _changes.close();
  }
}
