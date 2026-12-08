import 'package:flutter/material.dart';

import '../view_models/pet_view_model.dart';
import '../widgets/adopt_pet_dialog.dart';
import '../widgets/empty_pets_view.dart';
import '../widgets/feed_item_sheet.dart';
import '../widgets/pet_action_buttons.dart';
import '../widgets/pet_message_listener.dart';
import '../widgets/pet_selector.dart';
import '../widgets/pet_status_card.dart';

class PetScreen extends StatefulWidget {
  const PetScreen({super.key, required this.viewModel});

  final PetViewModel viewModel;

  @override
  State<PetScreen> createState() => _PetScreenState();
}

class _PetScreenState extends State<PetScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.start();
  }

  @override
  void didUpdateWidget(covariant PetScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel != widget.viewModel) {
      widget.viewModel.start();
    }
  }

  Future<void> _openFeedSheet() async {
    final vm = widget.viewModel;
    final selectedItemId = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return ListenableBuilder(
          listenable: vm,
          builder: (context, _) {
            return FeedItemSheet(
              options: vm.feedOptions,
              onSelect: (id) => Navigator.of(sheetContext).pop(id),
            );
          },
        );
      },
    );

    if (selectedItemId != null && mounted) {
      await vm.feedSelectedPet(selectedItemId);
    }
  }

  Future<void> _onAdoptPressed() async {
    final vm = widget.viewModel;
    final eligible = await vm.checkCanOpenAdoptDialog();
    if (!eligible || !mounted) return;

    final name = await showDialog<String>(
      context: context,
      builder: (_) => AdoptPetDialog(isFree: vm.canFreeAdopt),
    );
    if (name != null && mounted) {
      await vm.adoptPet(name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;

    return PetMessageListener(
      viewModel: vm,
      child: ListenableBuilder(
        listenable: vm,
        builder: (context, _) {
          if (vm.pets.isEmpty) {
            return EmptyPetsView(
              isBusy: vm.isBusy,
              onAdopt: _onAdoptPressed,
              onSkipHour: vm.skipOneHour,
            );
          }

          final pet = vm.selectedPet ?? vm.pets.first;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              PetSelector(
                pets: vm.pets,
                selectedPetId: pet.id,
                onSelect: vm.selectPet,
              ),
              const SizedBox(height: 16),
              PetStatusCard(
                pet: pet,
                activityLabel: vm.selectedPetActivityLabel,
              ),
              const SizedBox(height: 16),
              PetActionButtons(
                isBusy: vm.isBusy,
                onFeed: _openFeedSheet,
                onPlay: vm.playWithSelectedPet,
                onSleep: vm.sleepSelectedPet,
                onSkipHour: vm.skipOneHour,
                onAdopt: _onAdoptPressed,
              ),
            ],
          );
        },
      ),
    );
  }
}
