import 'package:flutter/material.dart';

import '../../domain/entities/app_settings.dart';

class SettingsProfileCard extends StatelessWidget {
  final AppSettings settings;
  final VoidCallback onEditTap;

  const SettingsProfileCard({
    super.key,
    required this.onEditTap,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withOpacity(0.06),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: Color(0xFF2B6BFF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  settings.userName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  settings.email,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 6),
                Text(
                  'Автомобиль: ${settings.currentVehicleLabel}',
                  style: const TextStyle(
                    color: Colors.white38,
                    fontSize: 12,
                  ), 
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onEditTap, 
            icon: const Icon(
              Icons.edit_outlined,
              color: Colors.white54,
            ),
          ),
        ],
      ),
    );
  }
}