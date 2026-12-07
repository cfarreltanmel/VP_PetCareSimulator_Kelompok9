import '../models/pet.dart';

abstract class PetRepository {
  List<Pet> get pets;

  bool get hasInitializedFirstPet;

  Stream<List<Pet>> watchPets();

  Pet? findById(String id);

  bool hasPetNamed(String name);

  Future<void> addPet(Pet pet);

  Future<void> updatePet(Pet pet);

  Future<void> updateAllPets(List<Pet> pets);

  Future<void> removePet(String petId);
}
