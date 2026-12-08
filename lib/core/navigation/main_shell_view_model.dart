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
    this._achievementUnlocks,
  }) {
    _currentHour = _clockRepository.currentHour;
    _needsFirstPetName =
        !_petRepository.hasInitializedFirstPet && _petRepository.pets.isEmpty;
  }

  final WalletRepository _walletRepository;
  final GameClockRepository _clockRepository;
  final PetRepository _petRepository;
  final Stream<String>? _achievementUnlocks;

  StreamSubscription<int>? _balanceSub;
  StreamSubscription<int>? _hourSub;
  StreamSubscription<List<Pet>>? _petsSub;
  StreamSubscription<String>? _achievementSub;
  Timer? _bannerTimer;

  int _balance = WalletRules.startingBalance;
  int _currentHour = TimeRules.initialHour;
  bool _needsFirstPetName = false;
  int _selectedTabIndex = 0;
  String? _activeBannerMessage;

  bool _started = false;
  bool _disposed = false;

  int get balance => _balance;
  int get currentHour => _currentHour;
  int get currentDay => TimeRules.dayOf(_currentHour);
  bool get isMarketDay => currentDay == PricingRules.marketDay;
  bool get needsFirstPetName => _needsFirstPetName;
  int get selectedTabIndex => _selectedTabIndex;
  String? get activeBannerMessage => _activeBannerMessage;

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

    _achievementSub = _achievementUnlocks?.listen(_showBanner);
  }

  void selectTab(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    _notify();
  }

  void dismissBanner() {
    _bannerTimer?.cancel();
    if (_activeBannerMessage == null) return;
    _activeBannerMessage = null;
    _notify();
  }

  void _showBanner(String achievementName) {
    _bannerTimer?.cancel();
    _activeBannerMessage = 'Pencapaian terbuka: $achievementName!';
    _notify();
    _bannerTimer = Timer(const Duration(seconds: 4), dismissBanner);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _bannerTimer?.cancel();
    _balanceSub?.cancel();
    _hourSub?.cancel();
    _petsSub?.cancel();
    _achievementSub?.cancel();
    super.dispose();
  }
}
