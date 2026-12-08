import 'package:pet_care_simulator/features/expeditions/domain/entities/destinations.dart';
import 'package:pet_care_simulator/features/expeditions/domain/entities/expedition.dart';
import 'package:pet_care_simulator/features/expeditions/domain/repositories/expedition_repository.dart';
import 'package:pet_care_simulator/features/pets/domain/models/pet.dart';
import 'package:pet_care_simulator/features/pets/domain/repositories/pet_repository.dart';
import 'package:pet_care_simulator/features/time/domain/repositories/game_clock_repository.dart';
import 'package:pet_care_simulator/features/expeditions/domain/exceptions/expedition_exception.dart';
import 'package:pet_care_simulator/features/expeditions/domain/rules/expedition_rules.dart';


class StartExpeditionUseCase {
  StartExpeditionUseCase({
    required ExpeditionRepository expeditions,
    required PetRepository pets,
    required GameClockRepository clock,
  })  : _expeditions = expeditions,
        _pets = pets,
        _clock = clock;

  final ExpeditionRepository _expeditions;
  final PetRepository _pets;
  final GameClockRepository _clock;

  /// Melempar [ExpeditionRejectedException] bila ditolak. Tidak menyentuh server.
  Future<void> call({
    required String petId,
    required Destination destination,
  }) async {
    final pet = _pets.findById(petId);
    if (pet == null) {
      throw const ExpeditionRejectedException(ExpeditionRules.noPetSelected);
    }

    // Urutan persis FR-EKS-02
    if (_expeditions.isPetOnExpedition(petId)) {
      throw const ExpeditionRejectedException(ExpeditionRules.onExpedition);
    }
    if (pet.stage.index < destination.minStage.index) {
      throw ExpeditionRejectedException(
        ExpeditionRules.stageNeeded(destination.minStage),
      );
    }
    if (pet.status == PetStatus.sakit) {
      throw const ExpeditionRejectedException(ExpeditionRules.mustBeHealthy);
    }
    if (pet.status == PetStatus.lapar) {
      throw const ExpeditionRejectedException(ExpeditionRules.mustKenyang);
    }
    if (pet.energy < destination.minEnergy) {
      throw const ExpeditionRejectedException(ExpeditionRules.notEnoughEnergy);
    }

    final startHour = _clock.currentHour;
    await _pets.updatePet(
      pet.copyWith(energy: pet.energy - destination.energyCost),
    );
    await _expeditions.startExpedition(
      Expedition(
        id: 'exp_${petId}_$startHour',
        petId: petId,
        destinationId: destination.id,
        destinationName: destination.name,
        startHour: startHour,
        endHour: startHour + destination.hours,
      ),
    );
  }
}