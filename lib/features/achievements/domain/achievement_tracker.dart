import '../../pets/domain/models/pet.dart';
import 'dart:async';

abstract class AchievementTracker {
  Future<void> onFeedCompleted({
    required String itemId,
    required bool wasSakit,
    required Pet updatedPet,
  });

  Future<void> onPetPlayed(Pet updatedPet);

  Future<void> onPetAdopted(int totalPets);

  Future<void> onTimeAdvanced();

  Future<void> onTransactionRecorded();

  Future<void> onExpeditionRewardClaimed();
}