import 'package:flutter/material.dart';

class DrawerHeaderBlock extends StatelessWidget {
  final String username;
  final String email;
  final String vehicleTitle;

  const DrawerHeaderBlock({
    super.key,
    required this.username,
    required this.email,
    required this.vehicleTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundColor: Color(0xFF2B6BFF),
            child: Icon(Icons.person_outline, color: Colors.white),
          ),
          const SizedBox(height: 14),
          const Text(
            'Alexander',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'example@mail.com',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Автомобиль: $vehicleTitle',
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}