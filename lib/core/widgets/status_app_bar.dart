import 'package:flutter/material.dart';

// App bar bersama (SRS 3.1): judul, coin chip, dan Hour n.
// Widget ini tidak mengenal repository. Nilainya dikirim dari ViewModel.
class StatusAppBar extends StatelessWidget implements PreferredSizeWidget {
  const StatusAppBar({
    super.key,
    required this.title,
    required this.coins,
    required this.hour,
    required this.onCoinTap,
  });

  final String title;
  final int coins;
  final int hour;
  final VoidCallback onCoinTap;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Text('Hour $hour'),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: ActionChip(
            avatar: const Icon(Icons.monetization_on, size: 18),
            label: Text('$coins'),
            onPressed: onCoinTap,
          ),
        ),
      ],
    );
  }
}