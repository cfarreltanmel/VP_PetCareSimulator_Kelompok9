import 'package:flutter/material.dart';

class EmptyPetsView extends StatelessWidget {
  const EmptyPetsView({
    super.key,
    required this.isBusy,
    required this.onAdopt,
    required this.onSkipHour,
  });

  final bool isBusy;
  final VoidCallback onAdopt;
  final VoidCallback onSkipHour;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 48).clamp(0, double.infinity),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.pets,
                      size: 56,
                      color: theme.colorScheme.outline,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Belum ada peliharaan',
                      style: theme.textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Koin dan isi tasmu tetap tersimpan. Adopsi peliharaan baru secara gratis!',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: isBusy ? null : onAdopt,
                          icon: const Icon(Icons.add),
                          label: const Text('Adopsi Gratis'),
                        ),
                        OutlinedButton.icon(
                          onPressed: isBusy ? null : onSkipHour,
                          icon: const Icon(Icons.fast_forward),
                          label: const Text('Skip 1 hour'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
