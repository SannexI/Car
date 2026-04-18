import 'package:flutter/material.dart';

class GarageHeader extends StatelessWidget {
  final VoidCallback? onMenuTap;

  const GarageHeader({
    super.key,
    this.onMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onMenuTap,
          icon: const Icon(Icons.menu, color: Colors.white),
        ),
        const SizedBox(width: 8),
        Text(
          'Гараж',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const Spacer(),
        const Icon(Icons.notifications_none, color: Colors.white),
      ],
    );
  }
}