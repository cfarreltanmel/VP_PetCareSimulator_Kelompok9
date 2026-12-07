import '../../../expeditions/domain/repositories/expedition_repository.dart';
import '../../../time/domain/rules/time_rules.dart';
import '../../../time/domain/use_cases/advance_time_use_case.dart';
import '../exceptions/pet_exception.dart';
import '../repositories/pet_repository.dart';
import '../rules/pet_rules.dart';

class SleepPetUseCase {
  SleepPetUseCase({
    required this._pets,
    required this._expeditions,
    required this._advanceTime,
  });

  final PetRepository _pets;
  final ExpeditionRepository _expeditions;
  final AdvanceTimeUseCase _advanceTime;

  Future<AdvanceTimeResult> call({required String petId}) async {
    final pet = _pets.findById(petId);
    if (pet == null) {
      throw StateError('Pet $petId not found');
    }

    if (_expeditions.isPetOnExpedition(petId)) {
      throw const PetException(PetRules.msgOnExpedition);
    }
    if (pet.energy >= PetRules.sleepMaxEnergy) {
      throw const PetException(PetRules.msgNotSleepy);
    }

    return _advanceTime(hours: TimeRules.sleepHours, sleepingPetId: petId);
  }
}
