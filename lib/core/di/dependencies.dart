import 'dart:async';
import 'dart:math';

import '../../features/achievements/domain/achievement_tracker.dart';
import '../../features/expeditions/domain/repositories/expedition_repository.dart';
import '../../features/pets/data/repositories/pet_repository_impl.dart';
import '../../features/pets/domain/models/pet.dart';
import '../../features/pets/domain/use_cases/adopt_pet_use_case.dart';
import '../../features/pets/domain/use_cases/feed_pet_use_case.dart';
import '../../features/pets/domain/use_cases/play_pet_use_case.dart';
import '../../features/pets/domain/use_cases/sleep_pet_use_case.dart';
import '../../features/pets/presentation/view_models/pet_view_model.dart';
import '../../features/shop/data/data_sources/shop_service.dart';
import '../../features/shop/data/repositories/daily_purchase_repository_implementation.dart';
import '../../features/shop/data/repositories/inventory_repository_implementation.dart';
import '../../features/shop/data/repositories/shop_repository_implementation.dart';
import '../../features/shop/domain/repositories/daily_purchase_repository.dart';
import '../../features/shop/domain/repositories/inventory_repository.dart';
import '../../features/shop/domain/repositories/shop_repository.dart';
import '../../features/shop/domain/use_cases/buy_item_use_case.dart';
import '../../features/shop/domain/use_cases/sell_item_use_case.dart';
import '../../features/shop/presentation/view_models/shop_view_model.dart';
import '../../features/time/data/repositories/game_clock_repository_impl.dart';
import '../../features/time/domain/use_cases/advance_time_use_case.dart';
import '../../features/wallet/data/repositories/wallet_repository_implementation.dart';
import '../../features/wallet/domain/repositories/wallet_repository.dart';
import '../../features/wallet/presentation/view_models/wallet_view_model.dart';
import '../navigation/main_shell_view_model.dart';
import '../services/storage_service.dart';

class AppDependencies {
  AppDependencies._({
    required this.clockRepository,
    required this.petRepository,
    required this.walletRepository,
    required this.inventoryRepository,
    required this.dailyPurchaseRepository,
    required this.shopRepository,
    required this.expeditionRepository,
    required this.achievementTracker,
    required this.mainShellViewModel,
    required this.petViewModel,
    required this.shopViewModel,
    required this.walletViewModel,
  });

  final GameClockRepositoryImpl clockRepository;
  final PetRepositoryImpl petRepository;
  final WalletRepository walletRepository;
  final InventoryRepository inventoryRepository;
  final DailyPurchaseRepository dailyPurchaseRepository;
  final ShopRepository shopRepository;
  final ExpeditionRepository expeditionRepository;
  final AchievementTracker achievementTracker;

  final MainShellViewModel mainShellViewModel;
  final PetViewModel petViewModel;
  final ShopViewModel shopViewModel;
  final WalletViewModel walletViewModel;

  static Future<AppDependencies> init({
    double serviceFailureRate = 0.1,
    Random? random,
  }) async {
    final storage = await StorageService.create();
    final shopService = ShopService(
      failureRate: serviceFailureRate,
      random: random,
    );

    final clockRepo = GameClockRepositoryImpl(storage);
    final petRepo = PetRepositoryImpl(storage);
    final walletRepo = WalletRepositoryImpl(storage);
    final inventoryRepo = InventoryRepositoryImpl(storage);
    final dailyPurchaseRepo = DailyPurchaseRepositoryImpl(storage);
    final shopRepo = ShopRepositoryImpl(shopService);

    // TODO(Module3): Replace with ExpeditionRepoImpl + AchievementTrackerImpl once Module3 merges.
    final expeditionRepo = _PendingExpeditionRepository();
    final achievementTracker = _PendingAchievementTracker();

    // Use-cases.
    final advanceTime = AdvanceTimeUseCase(
      clock: clockRepo,
      pets: petRepo,
      wallet: walletRepo,
      expeditions: expeditionRepo,
      achievements: achievementTracker,
    );
    final feedPet = FeedPetUseCase(
      pets: petRepo,
      inventory: inventoryRepo,
      clock: clockRepo,
      expeditions: expeditionRepo,
      achievements: achievementTracker,
    );
    final playPet = PlayPetUseCase(
      pets: petRepo,
      inventory: inventoryRepo,
      wallet: walletRepo,
      clock: clockRepo,
      expeditions: expeditionRepo,
      achievements: achievementTracker,
    );
    final sleepPet = SleepPetUseCase(
      pets: petRepo,
      expeditions: expeditionRepo,
      advanceTime: advanceTime,
    );
    final adoptPet = AdoptPetUseCase(
      pets: petRepo,
      wallet: walletRepo,
      clock: clockRepo,
      achievements: achievementTracker,
    );
    final buyItem = BuyItemUseCase(
      shop: shopRepo,
      inventory: inventoryRepo,
      wallet: walletRepo,
      daily: dailyPurchaseRepo,
    );
    final sellItem = SellItemUseCase(
      inventory: inventoryRepo,
      wallet: walletRepo,
    );

    // ViewModels.
    final mainShellViewModel = MainShellViewModel(
      walletRepository: walletRepo,
      clockRepository: clockRepo,
      petRepository: petRepo,
    );
    final petViewModel = PetViewModel(
      petRepository: petRepo,
      clockRepository: clockRepo,
      inventoryRepository: inventoryRepo,
      expeditionRepository: expeditionRepo,
      feedPet: feedPet,
      playPet: playPet,
      sleepPet: sleepPet,
      adoptPet: adoptPet,
      advanceTime: advanceTime,
    );
    final shopViewModel = ShopViewModel(
      shop: shopRepo,
      inventory: inventoryRepo,
      buyItem: buyItem,
      sellItem: sellItem,
      currentHour: () => clockRepo.currentHour,
    );
    final walletViewModel = WalletViewModel(wallet: walletRepo);

    return AppDependencies._(
      clockRepository: clockRepo,
      petRepository: petRepo,
      walletRepository: walletRepo,
      inventoryRepository: inventoryRepo,
      dailyPurchaseRepository: dailyPurchaseRepo,
      shopRepository: shopRepo,
      expeditionRepository: expeditionRepo,
      achievementTracker: achievementTracker,
      mainShellViewModel: mainShellViewModel,
      petViewModel: petViewModel,
      shopViewModel: shopViewModel,
      walletViewModel: walletViewModel,
    );
  }

  void dispose() {
    mainShellViewModel.dispose();
    petViewModel.dispose();
    shopViewModel.dispose();
    walletViewModel.dispose();
    clockRepository.dispose();
    petRepository.dispose();
  }
}

// Temporary no-op stubs so Modules A & B can run before Module 3 merges.
class _PendingExpeditionRepository implements ExpeditionRepository {
  @override
  bool isPetOnExpedition(String petId) => false;

  @override
  int? activeEndHourForPet(String petId) => null;

  @override
  Stream<void> watchExpeditions() => const Stream<void>.empty();

  @override
  Future<void> completeFinishedExpeditions(int currentHour) async {}
}

class _PendingAchievementTracker implements AchievementTracker {
  @override
  Future<void> onFeedCompleted({
    required String itemId,
    required bool wasSakit,
    required Pet updatedPet,
  }) async {}

  @override
  Future<void> onPetPlayed(Pet updatedPet) async {}

  @override
  Future<void> onPetAdopted(int totalPets) async {}

  @override
  Future<void> onTimeAdvanced() async {}

  @override
  Future<void> onTransactionRecorded() async {}

  @override
  Future<void> onExpeditionRewardClaimed() async {}
}
