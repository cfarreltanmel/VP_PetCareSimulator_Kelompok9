import 'package:flutter/material.dart';

import 'core/di/dependencies.dart';
import 'core/navigation/main_shell_screen.dart';
import 'core/theme/app_theme.dart';
import 'features/achievements/presentation/view/achievement_screen.dart';
import 'features/achievements/presentation/widgets/achievement_banner_host.dart';
import 'features/expeditions/presentation/view/expedition_screen.dart';
import 'features/pets/presentation/views/first_name_screen.dart';
import 'features/pets/presentation/views/pet_screen.dart';
import 'features/shop/presentation/views/shop_screen.dart';
import 'features/wallet/presentation/views/wallet_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = await AppDependencies.init();
  runApp(PetCareSimulatorApp(dependencies: dependencies));
}

class PetCareSimulatorApp extends StatefulWidget {
  const PetCareSimulatorApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  State<PetCareSimulatorApp> createState() => _PetCareSimulatorAppState();
}

class _PetCareSimulatorAppState extends State<PetCareSimulatorApp> {
  @override
  void dispose() {
    widget.dependencies.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deps = widget.dependencies;

    return MaterialApp(
      title: 'Pet Care Simulator',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      // UI-07: banner tampil di atas semua layar.
      builder: (context, child) => AchievementBannerHost(
        viewModel: deps.achievementViewModel,
        child: child!,
      ),
      home: MainShellScreen(
        viewModel: deps.mainShellViewModel,
        firstNameScreen: FirstNameScreen(viewModel: deps.petViewModel),
        petScreen: PetScreen(viewModel: deps.petViewModel),
        shopScreen: ShopScreen(viewModel: deps.shopViewModel),
        expeditionScreen: ExpeditionScreen(viewModel: deps.expeditionViewModel),
        achievementScreen: AchievementScreen(
          viewModel: deps.achievementViewModel,
        ),
        walletScreenBuilder: (_) =>
            WalletScreen(viewModel: deps.walletViewModel),
      ),
    );
  }
}