import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:pet_care_simulator/features/expeditions/presentation/view_model/expedition_view_model.dart';
import 'package:pet_care_simulator/features/expeditions/presentation/widgets/destination_card.dart';
import 'package:pet_care_simulator/features/expeditions/presentation/widgets/expedition_pet_selector.dart';
import 'package:pet_care_simulator/features/expeditions/presentation/widgets/pending_reward_card.dart';
import 'package:pet_care_simulator/features/expeditions/presentation/widgets/running_expedition_card.dart';

/// Main Expeditions tab screen (UI-05).
class ExpeditionScreen extends StatefulWidget {
  const ExpeditionScreen({super.key, required this.viewModel});

  final ExpeditionViewModel viewModel;

  @override
  State<ExpeditionScreen> createState() => _ExpeditionScreenState();
}

class _ExpeditionScreenState extends State<ExpeditionScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_onViewModelChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final vm = widget.viewModel;
      if (!vm.hasLoaded && !vm.isLoading) {
        vm.loadDestinations();
      }
    });
  }

  @override
  void didUpdateWidget(covariant ExpeditionScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel != widget.viewModel) {
      oldWidget.viewModel.removeListener(_onViewModelChanged);
      widget.viewModel.addListener(_onViewModelChanged);
    }
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onViewModelChanged);
    super.dispose();
  }

  void _onViewModelChanged() {
    final message = widget.viewModel.message;
    if (message == null || !mounted) return;
    widget.viewModel.clearMessage();

    void showSnackBar() {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => showSnackBar());
    } else {
      showSnackBar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final theme = Theme.of(context);
    final sectionStyle = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.bold,
    );
    final emptyStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Pilih Peliharaan', style: sectionStyle),
            const SizedBox(height: 8),
            ExpeditionPetSelector(
              pets: vm.pets,
              selectedPetId: vm.selectedPetId,
              onSelect: vm.selectPet,
            ),
            const SizedBox(height: 20),
            Text('Tujuan Ekspedisi', style: sectionStyle),
            const SizedBox(height: 8),
            if (vm.isLoading)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              )
            else if (vm.error != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(vm.error!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: vm.isLoading ? null : vm.loadDestinations,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              )
            else if (vm.destinations.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Belum ada tujuan tersedia.', style: emptyStyle),
                ),
              )
            else
              for (final dest in vm.destinations)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: DestinationCard(
                    destination: dest,
                    canDepart: !vm.isDeparting && vm.selectedPetId != null,
                    onDepart: () => vm.depart(dest),
                  ),
                ),
            const SizedBox(height: 20),
            Text(
              'Sedang Berlangsung (${vm.running.length})',
              style: sectionStyle,
            ),
            const SizedBox(height: 8),
            if (vm.running.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Tidak ada ekspedisi yang sedang berlangsung.',
                    style: emptyStyle,
                  ),
                ),
              )
            else
              for (final item in vm.running)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: RunningExpeditionCard(item: item),
                ),
            const SizedBox(height: 20),
            Text(
              'Hadiah Menunggu (${vm.pendingRewards.length})',
              style: sectionStyle,
            ),
            const SizedBox(height: 8),
            if (vm.pendingRewards.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Belum ada hadiah yang bisa diklaim.',
                    style: emptyStyle,
                  ),
                ),
              )
            else
              for (final reward in vm.pendingRewards)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: PendingRewardCard(
                    reward: reward,
                    isClaiming: vm.isClaiming(reward.id),
                    onClaim: () => vm.claim(reward.id),
                  ),
                ),
          ],
        );
      },
    );
  }
}