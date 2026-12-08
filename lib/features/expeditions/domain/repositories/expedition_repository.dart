import 'package:pet_care_simulator/features/expeditions/domain/entities/destinations.dart';
import 'package:pet_care_simulator/features/expeditions/domain/entities/expedition.dart';
import 'package:pet_care_simulator/features/expeditions/domain/entities/pending_reward.dart';
import 'package:pet_care_simulator/features/expeditions/domain/entities/reward.dart';

abstract class ExpeditionRepository {
  // --- Sudah ada (dipakai Modul A) ---
  bool isPetOnExpedition(String petId);
  int? activeEndHourForPet(String petId);
  Stream<void> watchExpeditions();
  Future<void> completeFinishedExpeditions(int currentHour);

  // --- Baca state (UI-05, UseCase) ---
  List<Expedition> get activeExpeditions;
  List<PendingReward> get pendingRewards;
  int get claimedRewardCount;

  // --- Stream tambahan ---
  Stream<void> watchPendingRewards();
  Stream<void> watchClaimedRewardCount();   // dipakai AchievementTracker (Penjelajah)

  // --- Server (service + mapper) ---
  Future<List<Destination>> fetchDestinations();          // throw ExpeditionUnavailableException
  Future<Reward> claimRewardFromServer(String destinationId); // throw RewardFailedException

  // --- Ubah state ---
  Future<void> startExpedition(Expedition expedition);    // dipanggil StartExpeditionUseCase
  Future<void> markRewardClaimed(String rewardId);        // hapus reward + claimedCount +1 (atomik)

  // --- Persistensi (NFR-DAT-01) ---
  Future<void> load();                                    // dipanggil sekali saat app start
}