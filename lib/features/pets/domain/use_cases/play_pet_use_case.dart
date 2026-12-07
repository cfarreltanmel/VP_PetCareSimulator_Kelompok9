import '../../../achievements/domain/achievement_tracker.dart';
import '../../../expeditions/domain/repositories/expedition_repository.dart';
import '../../../shop/domain/repositories/inventory_repository.dart';
import '../../../time/domain/repositories/game_clock_repository.dart';
import '../../../wallet/domain/repositories/wallet_repository.dart';
import '../../../wallet/domain/transaction.dart';
import '../exceptions/pet_exception.dart';
import '../models/pet.dart';
import '../repositories/pet_repository.dart';
import '../rules/pet_rules.dart';

class PlayPetUseCase {
  PlayPetUseCase({
    required this._pets,
    required this._inventory,
    required this._wallet,
    required this._clock,
    required this._expeditions,
    required this._achievements,
  });

  final PetRepository _pets;
  final InventoryRepository _inventory;
  final WalletRepository _wallet;
  final GameClockRepository _clock;
  final ExpeditionRepository _expeditions;
  final AchievementTracker _achievements;

  Future<Pet> call({required String petId}) async {
    final pet = _pets.findById(petId);
    if (pet == null) {
      throw StateError('Pet $petId not found');
    }

    if (_expeditions.isPetOnExpedition(petId)) {
      throw const PetException(PetRules.msgOnExpedition);
    }
    if (pet.status == PetStatus.sakit) {
      throw const PetException(PetRules.msgSickPlay);
    }
    if (pet.energy < PetRules.playMinEnergy) {
      throw const PetException(PetRules.msgTooTired);
    }

    final hasBola = await _inventory.quantityOf(PetRules.bolaId) > 0;
    final happinessDelta = hasBola
        ? PetRules.playHappinessGainWithBola
        : PetRules.playHappinessGain;
    final coinReward = pet.stage.playCoins;

    final updatedPet = pet.copyWith(
      happiness: pet.happiness + happinessDelta,
      energy: pet.energy + PetRules.playEnergyDelta,
      hunger: pet.hunger + PetRules.playHungerDelta,
      carePoints: pet.carePoints + PetRules.carePointsPerAction,
    );

    await _pets.updatePet(updatedPet);
    await _wallet.record(
      Transaction(
        hour: _clock.currentHour,
        amount: coinReward,
        description: PetRules.playTransactionDescription,
      ),
    );
    await _achievements.onPetPlayed(updatedPet);
    return updatedPet;
  }
}
