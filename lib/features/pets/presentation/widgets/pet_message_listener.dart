import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../view_models/pet_view_model.dart';

class PetMessageListener extends StatefulWidget {
  const PetMessageListener({
    super.key,
    required this.viewModel,
    required this.child,
  });

  final PetViewModel viewModel;
  final Widget child;

  @override
  State<PetMessageListener> createState() => _PetMessageListenerState();
}

class _PetMessageListenerState extends State<PetMessageListener> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_onViewModelChanged);
  }

  @override
  void didUpdateWidget(covariant PetMessageListener oldWidget) {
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
    final pending = <String>[];
    while (true) {
      final message = widget.viewModel.takeMessage();
      if (message == null) break;
      pending.add(message);
    }
    if (pending.isEmpty || !mounted) return;

    void showAll() {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      for (final message in pending) {
        messenger.showSnackBar(SnackBar(content: Text(message)));
      }
    }

    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => showAll());
    } else {
      showAll();
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
