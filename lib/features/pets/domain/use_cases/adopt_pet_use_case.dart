import '../../../achievements/domain/achievement_tracker.dart';
import '../../../time/domain/repositories/game_clock_repository.dart';
import '../../../wallet/domain/repositories/wallet_repository.dart';
import '../../../wallet/domain/transaction.dart';
import '../exceptions/pet_exception.dart';
import '../models/pet.dart';
import '../repositories/pet_repository.dart';
import '../rules/pet_rules.dart';

class AdoptPetUseCase {
  AdoptPetUseCase({
    required this._pets,
    required this._wallet,
    required this._clock,
    required this._achievements,
    String Function()? idGenerator,
  }) : _idGenerator = idGenerator ?? _defaultIdGenerator;

  final PetRepository _pets;
  final WalletRepository _wallet;
  final GameClockRepository _clock;
  final AchievementTracker _achievements;
  final String Function() _idGenerator;

  static int _idCounter = 0;

  static String _defaultIdGenerator() =>
      'pet_${DateTime.now().microsecondsSinceEpoch}_${++_idCounter}';

  Future<void> validateEligibility() async {
    final currentPets = _pets.pets;
    if (currentPets.isEmpty) return;

    if (currentPets.length >= PetRules.maxPets) {
      throw const PetException(PetRules.msgMaxPets);
    }

    final hasTeenOrAdult = currentPets.any(
      (pet) => pet.stage == PetStage.remaja || pet.stage == PetStage.dewasa,
    );
    if (!hasTeenOrAdult) {
      throw const PetException(PetRules.msgNeedTeenPet);
    }

    if (await _wallet.balance() < PetRules.adoptCost) {
      throw const PetException(PetRules.msgInsufficientCoins);
    }
  }

  Future<Pet> call({required String name}) async {
    final isFreeAdoption = _pets.pets.isEmpty;
    await validateEligibility();

    final trimmedName = name.trim();
    if (trimmedName.length < PetRules.minNameLength ||
        trimmedName.length > PetRules.maxNameLength) {
      throw const PetException(PetRules.msgInvalidNameLength);
    }
    if (_pets.hasPetNamed(trimmedName)) {
      throw const PetException(PetRules.msgDuplicateName);
    }

    if (!isFreeAdoption) {
      await _wallet.record(
        Transaction(
          hour: _clock.currentHour,
          amount: -PetRules.adoptCost,
          description: PetRules.adoptDescription(trimmedName),
        ),
      );
    }

    final newPet = Pet.initial(id: _idGenerator(), name: trimmedName);
    await _pets.addPet(newPet);
    await _achievements.onPetAdopted(_pets.pets.length);
    return newPet;
  }
}
