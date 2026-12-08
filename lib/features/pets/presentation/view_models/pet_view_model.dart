import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../expeditions/domain/repositories/expedition_repository.dart';
import '../../../shop/domain/inventory_entry.dart';
import '../../../shop/domain/repositories/inventory_repository.dart';
import '../../../time/domain/repositories/game_clock_repository.dart';
import '../../../time/domain/rules/time_rules.dart';
import '../../../time/domain/use_cases/advance_time_use_case.dart';
import '../../domain/exceptions/pet_exception.dart';
import '../../domain/models/pet.dart';
import '../../domain/repositories/pet_repository.dart';
import '../../domain/rules/pet_rules.dart';
import '../../domain/use_cases/adopt_pet_use_case.dart';
import '../../domain/use_cases/feed_pet_use_case.dart';
import '../../domain/use_cases/play_pet_use_case.dart';
import '../../domain/use_cases/sleep_pet_use_case.dart';

class FeedItemOption {
  const FeedItemOption({
    required this.id,
    required this.name,
    required this.effect,
    required this.quantity,
  });

  final String id;
  final String name;
  final String effect;
  final int quantity;

  bool get isOutOfStock => quantity <= 0;
}

class PetViewModel extends ChangeNotifier {
  PetViewModel({
    required this._petRepository,
    required this._clockRepository,
    required this._inventoryRepository,
    required this._expeditionRepository,
    required this._feedPet,
    required this._playPet,
    required this._sleepPet,
    required this._adoptPet,
    required this._advanceTime,
  }) {
    _pets = _petRepository.pets;
    _currentHour = _clockRepository.currentHour;
    _syncSelectedPet();
  }

  final PetRepository _petRepository;
  final GameClockRepository _clockRepository;
  final InventoryRepository _inventoryRepository;
  final ExpeditionRepository _expeditionRepository;
  final FeedPetUseCase _feedPet;
  final PlayPetUseCase _playPet;
  final SleepPetUseCase _sleepPet;
  final AdoptPetUseCase _adoptPet;
  final AdvanceTimeUseCase _advanceTime;

  StreamSubscription<List<Pet>>? _petsSub;
  StreamSubscription<int>? _clockSub;
  StreamSubscription<List<InventoryEntry>>? _inventorySub;
  StreamSubscription<void>? _expeditionSub;

  List<Pet> _pets = const [];
  int _currentHour = TimeRules.initialHour;
  final Map<String, int> _inventoryById = {};
  final List<String> _messages = [];

  String? _selectedPetId;
  bool _busy = false;
  bool _started = false;
  bool _disposed = false;

  static const _feedCatalog = [
    (
      id: PetRules.biskuitId,
      name: 'Biskuit',
      effect: 'Lapar ${PetRules.biskuitHungerDelta}',
    ),
    (
      id: PetRules.ikanId,
      name: 'Ikan Bakar',
      effect: 'Lapar ${PetRules.ikanHungerDelta}',
    ),
    (
      id: PetRules.obatId,
      name: 'Obat',
      effect:
          'Lapar ${PetRules.obatHungerDelta}, Senang +${PetRules.obatHappinessDelta}',
    ),
    (
      id: PetRules.vitaminId,
      name: 'Vitamin',
      effect: 'Energi +${PetRules.vitaminEnergyDelta} (1x/hari)',
    ),
  ];

  List<Pet> get pets => List.unmodifiable(_pets);
  String? get selectedPetId => _selectedPetId;
  int get currentHour => _currentHour;
  int get currentDay => TimeRules.dayOf(_currentHour);
  bool get isBusy => _busy;

  bool get needsFirstPetName =>
      !_petRepository.hasInitializedFirstPet && _pets.isEmpty;

  bool get canFreeAdopt =>
      _petRepository.hasInitializedFirstPet && _pets.isEmpty;

  Pet? get selectedPet {
    if (_selectedPetId == null) return null;
    for (final pet in _pets) {
      if (pet.id == _selectedPetId) return pet;
    }
    return null;
  }

  bool get isSelectedPetOnExpedition {
    final pet = selectedPet;
    return pet != null && _expeditionRepository.isPetOnExpedition(pet.id);
  }

  String get selectedPetActivityLabel {
    final pet = selectedPet;
    if (pet == null) return '';
    final endHour = _expeditionRepository.activeEndHourForPet(pet.id);
    if (endHour == null) return 'Di rumah';
    return 'Sedang berekspedisi sampai Jam $endHour';
  }

  List<FeedItemOption> get feedOptions => [
    for (final item in _feedCatalog)
      FeedItemOption(
        id: item.id,
        name: item.name,
        effect: item.effect,
        quantity: _inventoryById[item.id] ?? 0,
      ),
  ];

  String? takeMessage() {
    if (_messages.isEmpty) return null;
    return _messages.removeAt(0);
  }

  void start() {
    if (_started) return;
    _started = true;

    _petsSub = _petRepository.watchPets().listen((updatedPets) {
      _pets = updatedPets;
      _syncSelectedPet();
      _notify();
    });

    _clockSub = _clockRepository.watchHour().listen((hour) {
      _currentHour = hour;
      _notify();
    });

    _inventorySub = _inventoryRepository.watchInventory().listen((entries) {
      _inventoryById
        ..clear()
        ..addEntries(entries.map((e) => MapEntry(e.itemId, e.quantity)));
      _notify();
    });

    _expeditionSub = _expeditionRepository.watchExpeditions().listen((_) {
      _notify();
    });
  }

  void selectPet(String petId) {
    if (_selectedPetId == petId) return;
    if (_pets.any((pet) => pet.id == petId)) {
      _selectedPetId = petId;
      _notify();
    }
  }

  Future<bool> createFirstPet(String name) => _adoptWithSelection(name);

  Future<bool> checkCanOpenAdoptDialog() => _runAction(() async {
    await _adoptPet.validateEligibility();
  });

  Future<bool> adoptPet(String name) => _adoptWithSelection(name);

  Future<void> feedSelectedPet(String itemId) async {
    final pet = selectedPet;
    if (pet == null) return;
    await _runAction(() => _feedPet(petId: pet.id, itemId: itemId));
  }

  Future<void> playWithSelectedPet() async {
    final pet = selectedPet;
    if (pet == null) return;
    await _runAction(() => _playPet(petId: pet.id));
  }

  Future<void> sleepSelectedPet() async {
    final pet = selectedPet;
    if (pet == null) return;
    await _runAction(() async {
      final result = await _sleepPet(petId: pet.id);
      _messages.addAll(result.runawayMessages);
    });
  }

  Future<void> skipOneHour() async {
    await _runAction(() async {
      final result = await _advanceTime(hours: TimeRules.skipHours);
      _messages.addAll(result.runawayMessages);
    });
  }

  Future<bool> _adoptWithSelection(String name) => _runAction(() async {
    final created = await _adoptPet(name: name);
    _selectedPetId = created.id;
  });

  Future<bool> _runAction(Future<void> Function() action) async {
    if (_busy) return false;
    _busy = true;
    _notify();

    try {
      await action();
      return true;
    } on PetException catch (e) {
      _messages.add(e.message);
      return false;
    } catch (_) {
      _messages.add('Terjadi kesalahan, coba lagi');
      return false;
    } finally {
      _busy = false;
      _pets = _petRepository.pets;
      _currentHour = _clockRepository.currentHour;
      _syncSelectedPet();
      _notify();
    }
  }

  void _syncSelectedPet() {
    if (_pets.isEmpty) {
      _selectedPetId = null;
      return;
    }
    final stillExists = _pets.any((pet) => pet.id == _selectedPetId);
    if (!stillExists) {
      _selectedPetId = _pets.first.id;
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _petsSub?.cancel();
    _clockSub?.cancel();
    _inventorySub?.cancel();
    _expeditionSub?.cancel();
    super.dispose();
  }
}
