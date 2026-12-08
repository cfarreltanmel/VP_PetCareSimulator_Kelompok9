import 'package:flutter/material.dart';

import 'main_shell_view_model.dart';
import '../widgets/achievement_unlock_banner.dart';
import '../widgets/app_status_app_bar.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    required this.viewModel,
    required this.firstNameScreen,
    required this.petScreen,
    required this.shopScreen,
    required this.expeditionScreen,
    required this.achievementScreen,
    required this.walletScreenBuilder,
  });

  final MainShellViewModel viewModel;
  final Widget firstNameScreen;
  final Widget petScreen;
  final Widget shopScreen;
  final Widget expeditionScreen;
  final Widget achievementScreen;
  final WidgetBuilder walletScreenBuilder;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  static const _tabTitles = ['Peliharaan', 'Toko', 'Ekspedisi', 'Pencapaian'];

  @override
  void initState() {
    super.initState();
    widget.viewModel.start();
  }

  @override
  void didUpdateWidget(covariant MainShellScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel != widget.viewModel) {
      widget.viewModel.start();
    }
  }

  void _openWallet() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: widget.walletScreenBuilder));
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        if (vm.needsFirstPetName) {
          return widget.firstNameScreen;
        }

        final bannerMessage = vm.activeBannerMessage;
        return Scaffold(
          appBar: AppStatusAppBar(
            title: _tabTitles[vm.selectedTabIndex],
            currentHour: vm.currentHour,
            currentDay: vm.currentDay,
            isMarketDay: vm.isMarketDay,
            balance: vm.balance,
            onCoinTap: _openWallet,
          ),
          body: SafeArea(
            child: Column(
              children: [
                if (bannerMessage != null)
                  AchievementUnlockBanner(
                    message: bannerMessage,
                    onDismiss: vm.dismissBanner,
                  ),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: IndexedStack(
                        index: vm.selectedTabIndex,
                        children: [
                          widget.petScreen,
                          widget.shopScreen,
                          widget.expeditionScreen,
                          widget.achievementScreen,
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: vm.selectedTabIndex,
            onDestinationSelected: vm.selectTab,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.pets_outlined),
                selectedIcon: Icon(Icons.pets),
                label: 'Peliharaan',
              ),
              NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                selectedIcon: Icon(Icons.storefront),
                label: 'Toko',
              ),
              NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore),
                label: 'Ekspedisi',
              ),
              NavigationDestination(
                icon: Icon(Icons.emoji_events_outlined),
                selectedIcon: Icon(Icons.emoji_events),
                label: 'Pencapaian',
              ),
            ],
          ),
        );
      },
    );
  }
}
