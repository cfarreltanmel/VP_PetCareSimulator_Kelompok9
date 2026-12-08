import 'dart:async';

import 'package:flutter/material.dart';

import 'package:pet_care_simulator/features/achievements/presentation/view_model/achievement_view_model.dart';

/// UI-07: banner pencapaian di atas layar mana pun yang sedang terbuka.
/// Dipasang sekali lewat MaterialApp.builder.
class AchievementBannerHost extends StatefulWidget {
  const AchievementBannerHost({
    super.key,
    required this.viewModel,
    required this.child,
  });

  final AchievementViewModel viewModel;
  final Widget child;

  @override
  State<AchievementBannerHost> createState() => _AchievementBannerHostState();
}

class _AchievementBannerHostState extends State<AchievementBannerHost> {
  static const _visibleFor = Duration(seconds: 3);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_onChanged);
  }

  @override
  void didUpdateWidget(covariant AchievementBannerHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel != widget.viewModel) {
      oldWidget.viewModel.removeListener(_onChanged);
      widget.viewModel.addListener(_onChanged);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.viewModel.removeListener(_onChanged);
    super.dispose();
  }

  // Satu timer per banner. Setelah habis, banner berikutnya di antrean jalan.
  void _onChanged() {
    if (widget.viewModel.banner == null || _timer?.isActive == true) return;
    _timer = Timer(_visibleFor, () {
      widget.viewModel
          .dismissBanner(); // notify -> _onChanged -> timer berikutnya
    });
  }

  void _dismissNow() {
    _timer?.cancel();
    widget.viewModel.dismissBanner();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        ListenableBuilder(
          listenable: widget.viewModel,
          builder: (context, _) {
            final banner = widget.viewModel.banner;
            if (banner == null) return const SizedBox.shrink();
            final theme = Theme.of(context);
            final colors = theme.colorScheme;

            return SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Material(
                    elevation: 6,
                    borderRadius: BorderRadius.circular(12),
                    color: colors.primaryContainer,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _dismissNow,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.emoji_events,
                              color: colors.onPrimaryContainer,
                            ),
                            const SizedBox(width: 12),
                            Flexible(
                              child: Text(
                                'Pencapaian terbuka: ${banner.name} (+${banner.reward} koin)',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.onPrimaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
