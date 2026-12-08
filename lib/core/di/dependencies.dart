import 'dart:math';

import '../../features/achievements/data/repoimpl/achievment_repo_impl.dart';
import '../../features/achievements/domain/achievment_tracker_impl.dart';
import '../../features/achievements/presentation/view_model/achievement_view_model.dart';
import '../../features/expeditions/data/datasource/expedition_service.dart';
import '../../features/expeditions/data/repoimpl/expedition_repo_impl.dart';
import '../../features/expeditions/domain/repositories/expedition_repository.dart';
import '../../features/expeditions/domain/usecases/claim_reward_use_case.dart';
import '../../features/expeditions/domain/usecases/start_expedition_use_case.dart';
import '../../features/expeditions/presentation/view_model/expedition_view_model.dart';
import '../../features/pets/data/repositories/pet_repository_impl.dart';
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
    required this.achievementRepository,
    required this.achievementTracker,
    required this.mainShellViewModel,
    required this.petViewModel,
    required this.shopViewModel,
    required this.walletViewModel,
    required this.expeditionViewModel,
    required this.achievementViewModel,
  });

  final GameClockRepositoryImpl clockRepository;
  final PetRepositoryImpl petRepository;
  final WalletRepository walletRepository;
  final InventoryRepository inventoryRepository;
  final DailyPurchaseRepository dailyPurchaseRepository;
  final ShopRepository shopRepository;
  final ExpeditionRepository expeditionRepository;
  final AchievementRepositoryImpl achievementRepository;
  final AchievementTrackerImpl achievementTracker;

  final MainShellViewModel mainShellViewModel;
  final PetViewModel petViewModel;
  final ShopViewModel shopViewModel;
  final WalletViewModel walletViewModel;
  final ExpeditionViewModel expeditionViewModel;
  final AchievementViewModel achievementViewModel;

  static Future<AppDependencies> init({
    double serviceFailureRate = 0.1,
    Random? random,
  }) async {
    final storage = await StorageService.create();
    final shopService = ShopService(
      failureRate: serviceFailureRate,
      random: random,
    );
    final expeditionService = ExpeditionService(
      failureRate: serviceFailureRate,
      random: random,
    );

    // Repositories (satu instance per app, NFR-ARS-04).
    final clockRepo = GameClockRepositoryImpl(storage);
    final petRepo = PetRepositoryImpl(storage);
    final walletRepo = WalletRepositoryImpl(storage);
    final inventoryRepo = InventoryRepositoryImpl(storage);
    final dailyPurchaseRepo = DailyPurchaseRepositoryImpl(storage);
    final shopRepo = ShopRepositoryImpl(shopService);

    final expeditionRepo = ExpeditionRepoImpl(expeditionService, storage);
    await expeditionRepo.load(); // pulihkan ekspedisi dan reward (TC-25)

    final achievementRepo = AchievementRepositoryImpl(storage);

    // Tracker dibuat sebelum use case yang memakainya.
    final achievementTracker = AchievementTrackerImpl(
      achievements: achievementRepo,
      wallet: walletRepo,
      pets: petRepo,
      expeditions: expeditionRepo,
      clock: clockRepo,
    )..start();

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
    final startExpedition = StartExpeditionUseCase(
      expeditions: expeditionRepo,
      pets: petRepo,
      clock: clockRepo,
    );
    final claimReward = ClaimRewardUseCase(
      expeditions: expeditionRepo,
      wallet: walletRepo,
      inventory: inventoryRepo,
      shop: shopRepo,
      clock: clockRepo,
      achievements: achievementTracker,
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
    final expeditionViewModel = ExpeditionViewModel(
      expeditions: expeditionRepo,
      pets: petRepo,
      clock: clockRepo,
      startExpedition: startExpedition,
      claimReward: claimReward,
    );
    final achievementViewModel = AchievementViewModel(
      achievements: achievementRepo,
    );

    return AppDependencies._(
      clockRepository: clockRepo,
      petRepository: petRepo,
      walletRepository: walletRepo,
      inventoryRepository: inventoryRepo,
      dailyPurchaseRepository: dailyPurchaseRepo,
      shopRepository: shopRepo,
      expeditionRepository: expeditionRepo,
      achievementRepository: achievementRepo,
      achievementTracker: achievementTracker,
      mainShellViewModel: mainShellViewModel,
      petViewModel: petViewModel,
      shopViewModel: shopViewModel,
      walletViewModel: walletViewModel,
      expeditionViewModel: expeditionViewModel,
      achievementViewModel: achievementViewModel,
    );
  }

  void dispose() {
    // ViewModel dulu, baru tracker dan repository.
    mainShellViewModel.dispose();
    petViewModel.dispose();
    shopViewModel.dispose();
    walletViewModel.dispose();
    expeditionViewModel.dispose();
    achievementViewModel.dispose();
    achievementTracker.dispose();
    achievementRepository.dispose();
    clockRepository.dispose();
    petRepository.dispose();
  }
}