import 'dart:async';
import 'package:flutter/foundation.dart';

import 'package:pet_care_simulator/features/expeditions/domain/entities/destinations.dart';
import 'package:pet_care_simulator/features/expeditions/domain/entities/pending_reward.dart';
import 'package:pet_care_simulator/features/expeditions/domain/exceptions/expedition_exception.dart';
import 'package:pet_care_simulator/features/expeditions/domain/rules/expedition_rules.dart';
import 'package:pet_care_simulator/features/expeditions/domain/repositories/expedition_repository.dart';
import 'package:pet_care_simulator/features/expeditions/domain/usecases/claim_reward_use_case.dart';
import 'package:pet_care_simulator/features/expeditions/domain/usecases/start_expedition_use_case.dart';
import 'package:pet_care_simulator/features/pets/domain/models/pet.dart';
import 'package:pet_care_simulator/features/pets/domain/repositories/pet_repository.dart';
import 'package:pet_care_simulator/features/time/domain/repositories/game_clock_repository.dart';

class RunningExpeditionItem {
  const RunningExpeditionItem({
    required this.petName,
    required this.destinationName,
    required this.remainingHours,
  });

  final String petName;
  final String destinationName;
  final int remainingHours;
}

class ExpeditionViewModel extends ChangeNotifier {
  ExpeditionViewModel({
    required ExpeditionRepository expeditions,
    required PetRepository pets,
    required GameClockRepository clock,
    required StartExpeditionUseCase startExpedition,
    required ClaimRewardUseCase claimReward,
  })  : _expeditions = expeditions,
        _pets = pets,
        _clock = clock,
        _startExpedition = startExpedition,
        _claimReward = claimReward {
    _subs = [
      _expeditions.watchExpeditions().listen((_) => notifyListeners()),
      _expeditions.watchPendingRewards().listen((_) => notifyListeners()),
      _pets.watchPets().listen((_) => notifyListeners()),
      _clock.watchHour().listen((_) => notifyListeners()),
    ];
  }

  final ExpeditionRepository _expeditions;
  final PetRepository _pets;
  final GameClockRepository _clock;
  final StartExpeditionUseCase _startExpedition;
  final ClaimRewardUseCase _claimReward;
  late final List<StreamSubscription<dynamic>> _subs;

  bool _disposed = false;

  // --- State layar ---
  List<Destination> _destinations = const [];
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;
  String? _message;
  String? _selectedPetId;
  bool _isDeparting = false;
  final Set<String> _claiming = {};

  // --- Getter untuk View ---
  List<Destination> get destinations => _destinations;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;
  String? get message => _message;
  bool get isDeparting => _isDeparting;

  List<Pet> get pets => _pets.pets;

  /// Pet terpilih. Jatuh ke pet pertama bila belum dipilih atau pet sudah hilang
  /// (mis. kabur).
  String? get selectedPetId {
    final all = _pets.pets;
    if (all.isEmpty) return null;
    if (_selectedPetId != null && all.any((p) => p.id == _selectedPetId)) {
      return _selectedPetId;
    }
    return all.first.id;
  }

  List<RunningExpeditionItem> get running {
    final now = _clock.currentHour;
    return _expeditions.activeExpeditions.map((e) {
      final remaining = e.endHour - now;
      return RunningExpeditionItem(
        petName: _pets.findById(e.petId)?.name ?? '-',
        destinationName: e.destinationName,
        remainingHours: remaining < 0 ? 0 : remaining,
      );
    }).toList();
  }

  List<PendingReward> get pendingRewards => _expeditions.pendingRewards;

  bool isClaiming(String rewardId) => _claiming.contains(rewardId);

  // --- Aksi ---
  void selectPet(String petId) {
    _selectedPetId = petId;
    notifyListeners();
  }

  void clearMessage() => _message = null; // sengaja tanpa notify

  /// FR-EKS-01. Dipanggil saat layar pertama dibuka dan saat Retry.
  Future<void> loadDestinations() async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _destinations = await _expeditions.fetchDestinations();
      _hasLoaded = true;
    } on ExpeditionUnavailableException {
      _error = ExpeditionRules.loadFailed;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// FR-EKS-02. Tidak menyentuh server, tapi dijaga dari tap ganda karena
  /// ada beberapa await di use case.
  Future<void> depart(Destination destination) async {
    if (_isDeparting) return;
    final petId = selectedPetId;
    if (petId == null) {
      _showMessage(ExpeditionRules.noPetSelected);
      return;
    }
    _isDeparting = true;
    notifyListeners();
    try {
      await _startExpedition(petId: petId, destination: destination);
    } on ExpeditionRejectedException catch (e) {
      _showMessage(e.message);
    } finally {
      _isDeparting = false;
      notifyListeners();
    }
  }

  /// FR-EKS-05. Tombol tetap disabled selama [isClaiming].
  Future<void> claim(String rewardId) async {
    if (!_claiming.add(rewardId)) return;
    notifyListeners();
    try {
      await _claimReward(rewardId);
    } on RewardFailedException {
      _showMessage(ExpeditionRules.claimFailed);
    } finally {
      _claiming.remove(rewardId);
      notifyListeners();
    }
  }

  void _showMessage(String text) {
    _message = text;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners(); // aman bila async selesai setelah dispose
  }

  @override
  void dispose() {
    _disposed = true;
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}