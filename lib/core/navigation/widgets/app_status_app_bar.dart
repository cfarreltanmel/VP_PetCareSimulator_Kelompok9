import 'package:flutter/material.dart';

class AppStatusAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppStatusAppBar({
    super.key,
    required this.title,
    required this.currentHour,
    required this.currentDay,
    required this.isMarketDay,
    required this.balance,
    required this.onCoinTap,
  });

  final String title;
  final int currentHour;
  final int currentDay;
  final bool isMarketDay;
  final int balance;
  final VoidCallback onCoinTap;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppBar(
      titleSpacing: 16,
      title: Row(
        children: [
          Expanded(
            child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 8),
          Flexible(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isMarketDay
                            ? colors.tertiaryContainer
                            : colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isMarketDay ? Icons.local_offer : Icons.schedule,
                            size: 16,
                            color: isMarketDay
                                ? colors.onTertiaryContainer
                                : colors.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isMarketDay
                                ? 'Jam $currentHour • Pasar'
                                : 'Jam $currentHour (H$currentDay)',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: isMarketDay
                                  ? colors.onTertiaryContainer
                                  : colors.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Material(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: onCoinTap,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.monetization_on,
                                size: 18,
                                color: colors.onPrimaryContainer,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '$balance',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: colors.onPrimaryContainer,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
