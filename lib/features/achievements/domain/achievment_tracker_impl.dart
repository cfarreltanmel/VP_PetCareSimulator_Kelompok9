import 'dart:async';
import 'package:flutter/foundation.dart';

import 'package:pet_care_simulator/features/achievements/domain/repositories/achievment_repository.dart';
import 'package:pet_care_simulator/features/achievements/domain/achievement_tracker.dart';
import 'package:pet_care_simulator/features/achievements/domain/rules/achievment_rules.dart';
import 'package:pet_care_simulator/features/expeditions/domain/repositories/expedition_repository.dart';
import 'package:pet_care_simulator/features/pets/domain/models/pet.dart';
import 'package:pet_care_simulator/features/pets/domain/repositories/pet_repository.dart';
import 'package:pet_care_simulator/features/time/domain/repositories/game_clock_repository.dart';
import 'package:pet_care_simulator/features/wallet/domain/transaction.dart';
import 'package:pet_care_simulator/features/wallet/domain/repositories/wallet_repository.dart';


class AchievementTrackerImpl implements AchievementTracker {
  AchievementTrackerImpl({
    required AchievementRepository achievements,
    required WalletRepository wallet,
    required PetRepository pets,
    required ExpeditionRepository expeditions,
    required GameClockRepository clock,
  })  : _achievements = achievements,
        _wallet = wallet,
        _pets = pets,
        _expeditions = expeditions,
        _clock = clock;

  final AchievementRepository _achievements;
  final WalletRepository _wallet;
  final PetRepository _pets;
  final ExpeditionRepository _expeditions;
  final GameClockRepository _clock;

  StreamSubscription<int>? _balanceSub;

  /// Jaring pengaman Juragan: transaksi dari modul mana pun yang lupa memanggil
  /// onTransactionRecorded tetap terevaluasi. Idempoten, aman dipanggil ganda.
  void start() {
    _balanceSub = _wallet.watchBalance().listen((_) => _safely(onTransactionRecorded));
  }

  @override
  Future<void> onFeedCompleted({
    required String itemId,
    required bool wasSakit,
    required Pet updatedPet,
  }) async {
    await _unlock(AchievementRules.sahabatPertama);
    if (itemId == AchievementRules.medicineItemId &&
        wasSakit &&
        updatedPet.status != PetStatus.sakit) {
      await _unlock(AchievementRules.dokterHewan);
    }
    await _checkAdult(updatedPet);
  }

  @override
  Future<void> onPetPlayed(Pet updatedPet) => _checkAdult(updatedPet);

  @override
  Future<void> onPetAdopted(int totalPets) async {
    if (totalPets >= AchievementRules.familyPetCount) {
      await _unlock(AchievementRules.keluargaBesar);
    }
  }

  @override
  Future<void> onTimeAdvanced() async {
    if (_pets.pets.any((p) => p.stage == PetStage.dewasa)) {
      await _unlock(AchievementRules.tumbuhDewasa);
    }
  }

  @override
  Future<void> onTransactionRecorded() async {
    if (await _wallet.balance() >= AchievementRules.juraganBalance) {
      await _unlock(AchievementRules.juragan);
    }
  }

  @override
  Future<void> onExpeditionRewardClaimed() async {
    if (_expeditions.claimedRewardCount >= AchievementRules.penjelajahClaims) {
      await _unlock(AchievementRules.penjelajah);
    }
  }

  Future<void> _checkAdult(Pet pet) async {
    if (pet.stage == PetStage.dewasa) {
      await _unlock(AchievementRules.tumbuhDewasa);
    }
  }

  /// Tandai dulu (repository), bayar sesudahnya. Id yang sudah terbuka -> null.
  Future<void> _unlock(String id) async {
    final hour = _clock.currentHour;
    final unlocked = await _achievements.unlock(id, hour);
    if (unlocked == null) return;
    await _wallet.record(Transaction(
      hour: hour,
      amount: unlocked.reward,
      description: AchievementRules.rewardTitle(unlocked.name),
    ));
    // Hadiah juga transaksi: bisa mendorong saldo ke >= 300.
    await onTransactionRecorded();
  }

  Future<void> _safely(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      debugPrint('AchievementTracker gagal: $e');
    }
  }

  void dispose() => _balanceSub?.cancel();
}