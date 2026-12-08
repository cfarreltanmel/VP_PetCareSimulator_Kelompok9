import 'dart:async';

import 'package:pet_care_simulator/features/expeditions/domain/entities/destinations.dart';
import 'package:pet_care_simulator/features/expeditions/domain/entities/expedition.dart';
import 'package:pet_care_simulator/features/expeditions/domain/entities/pending_reward.dart';
import 'package:pet_care_simulator/features/expeditions/domain/entities/reward.dart';
import 'package:pet_care_simulator/features/expeditions/domain/exceptions/expedition_exception.dart';
import 'package:pet_care_simulator/features/expeditions/domain/repositories/expedition_repository.dart';
import 'package:pet_care_simulator/features/expeditions/data/datasource/expedition_service.dart';
import 'package:pet_care_simulator/features/expeditions/data/mapper/destination_mapper.dart';
import 'package:pet_care_simulator/features/expeditions/data/mapper/reward_mapper.dart';
import 'package:pet_care_simulator/core/services/storage_service.dart';

class ExpeditionRepoImpl implements ExpeditionRepository {
  ExpeditionRepoImpl(this._service, this._storage);

  final ExpeditionService _service;
  final StorageService _storage;

  static const _storageKey = 'expedition_state';

  List<Expedition> _active = const [];
  List<PendingReward> _pending = const [];
  int _claimedCount = 0;

  final _expeditionsCtrl = StreamController<void>.broadcast();
  final _pendingCtrl = StreamController<void>.broadcast();
  final _claimedCtrl = StreamController<void>.broadcast();

  @override
  List<Expedition> get activeExpeditions => _active;
  @override
  List<PendingReward> get pendingRewards => _pending;
  @override
  int get claimedRewardCount => _claimedCount;

  @override
  Stream<void> watchExpeditions() => _expeditionsCtrl.stream;
  @override
  Stream<void> watchPendingRewards() => _pendingCtrl.stream;
  @override
  Stream<void> watchClaimedRewardCount() => _claimedCtrl.stream;

  @override
  bool isPetOnExpedition(String petId) => _active.any((e) => e.petId == petId);

  @override
  int? activeEndHourForPet(String petId) {
    for (final e in _active) {
      if (e.petId == petId) return e.endHour;
    }
    return null;
  }

  @override
  Future<List<Destination>> fetchDestinations() async {
    try {
      final raw = await _service.fetchDestinations();
      return raw.map(DestinationMapper.fromMap).toList();
    } on Exception {
      throw const ExpeditionUnavailableException();
    }
  }

  @override
  Future<Reward> claimRewardFromServer(String destinationId) async {
    try {
      return RewardMapper.fromMap(await _service.claimReward(destinationId));
    } on Exception {
      throw const RewardFailedException();
    }
  }

  @override
  Future<void> startExpedition(Expedition expedition) async {
    _active = [..._active, expedition];
    await _persist();
    _expeditionsCtrl.add(null);
  }

  @override
  Future<void> completeFinishedExpeditions(int currentHour) async {
    final finished = _active.where((e) => currentHour >= e.endHour).toList();
    if (finished.isEmpty) return; 

    _active = _active.where((e) => currentHour < e.endHour).toList();
    _pending = [
      ..._pending,
      for (final e in finished)
        PendingReward(
          id: 'reward_${e.id}',
          expeditionId: e.id,
          destinationId: e.destinationId,
          destinationName: e.destinationName,
        ),
    ];
    await _persist();
    _expeditionsCtrl.add(null);
    _pendingCtrl.add(null);
  }

  @override
  Future<void> markRewardClaimed(String rewardId) async {
    if (!_pending.any((r) => r.id == rewardId)) return;
    _pending = _pending.where((r) => r.id != rewardId).toList();
    _claimedCount += 1;
    await _persist();
    _pendingCtrl.add(null);
    _claimedCtrl.add(null);
  }

  @override
  Future<void> load() async {
    final json = _storage.readJson(_storageKey);
    if (json == null) return;

    _active = (json['active'] as List)
        .map((e) => Expedition.fromJson(e as Map<String, dynamic>))
        .toList();
    _pending = (json['pending'] as List)
        .map((e) => PendingReward.fromJson(e as Map<String, dynamic>))
        .toList();
    _claimedCount = json['claimedCount'] as int;

    _expeditionsCtrl.add(null);
    _pendingCtrl.add(null);
    _claimedCtrl.add(null);
  }

  Future<void> _persist() => _storage.writeJson(_storageKey, {
    'active': _active.map((e) => e.toJson()).toList(),
    'pending': _pending.map((e) => e.toJson()).toList(),
    'claimedCount': _claimedCount,
  });
}
