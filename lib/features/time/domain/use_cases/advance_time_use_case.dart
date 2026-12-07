import '../../../achievements/domain/achievement_tracker.dart';
import '../../../expeditions/domain/repositories/expedition_repository.dart';
import '../../../pets/domain/models/pet.dart';
import '../../../pets/domain/repositories/pet_repository.dart';
import '../../../pets/domain/rules/pet_rules.dart';
import '../../../wallet/domain/repositories/wallet_repository.dart';
import '../../../wallet/domain/transaction.dart';
import '../repositories/game_clock_repository.dart';
import '../rules/time_rules.dart';

/// Output returned after advancing simulated time, including any runaway alerts.
class AdvanceTimeResult {
  const AdvanceTimeResult({
    required this.currentHour,
    required this.runawayMessages,
  });

  final int currentHour;
  final List<String> runawayMessages;
}

/// Advances simulated time hour-by-hour in strict FR-WKT-02 order.
class AdvanceTimeUseCase {
  AdvanceTimeUseCase({
    required this._clock,
    required this._pets,
    required this._wallet,
    required this._expeditions,
    required this._achievements,
  });

  final GameClockRepository _clock;
  final PetRepository _pets;
  final WalletRepository _wallet;
  final ExpeditionRepository _expeditions;
  final AchievementTracker _achievements;

  /// Advances the clock by [hours] (1 for Skip, 3 for Sleep of [sleepingPetId]).
  Future<AdvanceTimeResult> call({
    int hours = TimeRules.skipHours,
    String? sleepingPetId,
  }) async {
    if (hours <= 0) {
      throw ArgumentError.value(hours, 'hours', 'Must be positive');
    }

    final runawayMessages = <String>[];

    for (var i = 0; i < hours; i++) {
      await _clock.incrementHour();
      final currentHour = _clock.currentHour;

      await _processPetHour(
        sleepingPetId: sleepingPetId,
        runawayMessages: runawayMessages,
      );

      // Step 4: Allowance at multiples of 24 (FR-WKT-04).
      if (TimeRules.isAllowanceHour(currentHour)) {
        await _wallet.record(
          Transaction(
            hour: currentHour,
            amount: TimeRules.allowanceCoins,
            description: TimeRules.allowanceDescription,
          ),
        );
      }

      // Step 5: Mark finished expeditions after processing their end hour (FR-EKS-04).
      await _expeditions.completeFinishedExpeditions(currentHour);

      // Step 6: Evaluate achievements after stats, runaways, and allowance (FR-PCP-02).
      await _achievements.onTimeAdvanced();
    }

    return AdvanceTimeResult(
      currentHour: _clock.currentHour,
      runawayMessages: List.unmodifiable(runawayMessages),
    );
  }

  /// Runs FR-WKT-02 Steps 1-3 for one simulated hour across all owned pets.
  Future<void> _processPetHour({
    required String? sleepingPetId,
    required List<String> runawayMessages,
  }) async {
    final currentPets = List<Pet>.of(_pets.pets);
    if (currentPets.isEmpty) return;

    final remainingPets = <Pet>[];

    for (final pet in currentPets) {
      final onExpedition = _expeditions.isPetOnExpedition(pet.id);

      // Step 1: Hourly stat update (FR-WKT-03).
      final updated = _applyHourlyStats(
        pet,
        onExpedition: onExpedition,
        isSleeping: sleepingPetId != null && pet.id == sleepingPetId,
      );

      // Step 2: Consecutive sick-hour counter; expedition pets are excluded (FR-PET-09).
      final withSickCounter = onExpedition
          ? updated
          : updated.copyWith(
              sickHours: updated.status == PetStatus.sakit
                  ? updated.sickHours + 1
                  : 0,
            );

      // Step 3: Pets at 24 consecutive sick hours run away (FR-PET-09).
      if (!onExpedition &&
          withSickCounter.sickHours >= PetRules.runawaySickHours) {
        runawayMessages.add(PetRules.runawayMessage(withSickCounter.name));
      } else {
        remainingPets.add(withSickCounter);
      }
    }

    await _pets.updateAllPets(remainingPets);
  }

  Pet _applyHourlyStats(
    Pet pet, {
    required bool onExpedition,
    required bool isSleeping,
  }) {
    if (onExpedition) {
      return pet.copyWith(
        hunger: pet.hunger + TimeRules.expeditionHungerDelta,
        age: pet.age + TimeRules.hourlyAgeDelta,
      );
    }

    if (isSleeping) {
      return pet.copyWith(
        energy: pet.energy + TimeRules.sleepEnergyDelta,
        hunger: pet.hunger + TimeRules.sleepHungerDelta,
        happiness: pet.happiness + TimeRules.sleepHappinessDelta,
        age: pet.age + TimeRules.hourlyAgeDelta,
      );
    }

    return pet.copyWith(
      hunger: pet.hunger + TimeRules.homeHungerDelta,
      happiness: pet.happiness + TimeRules.homeHappinessDelta,
      energy: pet.energy + TimeRules.homeEnergyDelta,
      age: pet.age + TimeRules.hourlyAgeDelta,
    );
  }
}
