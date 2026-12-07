import '../../../achievements/domain/achievement_tracker.dart';
import '../../../expeditions/domain/repositories/expedition_repository.dart';
import '../../../shop/domain/repositories/inventory_repository.dart';
import '../../../time/domain/repositories/game_clock_repository.dart';
import '../exceptions/pet_exception.dart';
import '../models/pet.dart';
import '../repositories/pet_repository.dart';
import '../rules/pet_rules.dart';

class FeedPetUseCase {
  FeedPetUseCase({
    required this._pets,
    required this._inventory,
    required this._clock,
    required this._expeditions,
    required this._achievements,
  });

  final PetRepository _pets;
  final InventoryRepository _inventory;
  final GameClockRepository _clock;
  final ExpeditionRepository _expeditions;
  final AchievementTracker _achievements;

  Future<Pet> call({required String petId, required String itemId}) async {
    final pet = _pets.findById(petId);
    if (pet == null) {
      throw StateError('Pet $petId not found');
    }

    if (_expeditions.isPetOnExpedition(petId)) {
      throw const PetException(PetRules.msgOnExpedition);
    }

    if (await _inventory.quantityOf(itemId) < 1) {
      throw const PetException(PetRules.msgOutOfStock);
    }

    final isSakit = pet.status == PetStatus.sakit;
    if (isSakit && itemId != PetRules.obatId) {
      throw const PetException(PetRules.msgSickFeedNeedsMedicine);
    }
    if (!isSakit && itemId == PetRules.obatId) {
      throw const PetException(PetRules.msgNotSick);
    }

    final isFood = itemId == PetRules.biskuitId || itemId == PetRules.ikanId;
    if (isFood && pet.hunger < PetRules.foodMinHunger) {
      throw const PetException(PetRules.msgStillFull);
    }

    final currentDay = _clock.currentDay;
    if (itemId == PetRules.vitaminId && pet.lastVitaminDay == currentDay) {
      throw const PetException(PetRules.msgVitaminAlreadyTaken);
    }

    final updatedPet = _applyItemEffect(pet, itemId, currentDay);

    await _inventory.remove(itemId, 1);
    await _pets.updatePet(updatedPet);
    await _achievements.onFeedCompleted(
      itemId: itemId,
      wasSakit: isSakit,
      updatedPet: updatedPet,
    );
    return updatedPet;
  }

  Pet _applyItemEffect(Pet pet, String itemId, int currentDay) {
    final nextCp = pet.carePoints + PetRules.carePointsPerAction;
    return switch (itemId) {
      PetRules.biskuitId => pet.copyWith(
        hunger: pet.hunger + PetRules.biskuitHungerDelta,
        carePoints: nextCp,
      ),
      PetRules.ikanId => pet.copyWith(
        hunger: pet.hunger + PetRules.ikanHungerDelta,
        carePoints: nextCp,
      ),
      PetRules.obatId => pet.copyWith(
        hunger: pet.hunger + PetRules.obatHungerDelta,
        happiness: pet.happiness + PetRules.obatHappinessDelta,
        carePoints: nextCp,
      ),
      PetRules.vitaminId => pet.copyWith(
        energy: pet.energy + PetRules.vitaminEnergyDelta,
        lastVitaminDay: currentDay,
        carePoints: nextCp,
      ),
      _ => throw ArgumentError.value(itemId, 'itemId', 'Item cannot be fed'),
    };
  }
}
