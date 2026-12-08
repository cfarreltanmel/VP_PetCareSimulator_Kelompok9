import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../features/pets/domain/models/pet.dart';
import '../../features/pets/domain/repositories/pet_repository.dart';
import '../../features/shop/domain/pricing_rules.dart';
import '../../features/time/domain/repositories/game_clock_repository.dart';
import '../../features/time/domain/rules/time_rules.dart';
import '../../features/wallet/domain/repositories/wallet_repository.dart';
import '../../features/wallet/domain/wallet_rules.dart';

class MainShellViewModel extends ChangeNotifier {
  MainShellViewModel({
    required this._walletRepository,
    required this._clockRepository,
    required this._petRepository,
  }) {
    _currentHour = _clockRepository.currentHour;
    _needsFirstPetName =
        !_petRepository.hasInitializedFirstPet && _petRepository.pets.isEmpty;
  }

  final WalletRepository _walletRepository;
  final GameClockRepository _clockRepository;
  final PetRepository _petRepository;

  StreamSubscription<int>? _balanceSub;
  StreamSubscription<int>? _hourSub;
  StreamSubscription<List<Pet>>? _petsSub;

  int _balance = WalletRules.startingBalance;
  int _currentHour = TimeRules.initialHour;
  bool _needsFirstPetName = false;
  int _selectedTabIndex = 0;

  bool _started = false;
  bool _disposed = false;

  int get balance => _balance;
  int get currentHour => _currentHour;
  int get currentDay => TimeRules.dayOf(_currentHour);
  bool get isMarketDay => currentDay == PricingRules.marketDay;
  bool get needsFirstPetName => _needsFirstPetName;
  int get selectedTabIndex => _selectedTabIndex;

  void start() {
    if (_started) return;
    _started = true;

    _balanceSub = _walletRepository.watchBalance().listen((value) {
      _balance = value;
      _notify();
    });

    _hourSub = _clockRepository.watchHour().listen((hour) {
      _currentHour = hour;
      _notify();
    });

    _petsSub = _petRepository.watchPets().listen((pets) {
      _needsFirstPetName =
          !_petRepository.hasInitializedFirstPet && pets.isEmpty;
      _notify();
    });
  }

  void selectTab(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _balanceSub?.cancel();
    _hourSub?.cancel();
    _petsSub?.cancel();
    super.dispose();
  }
}
