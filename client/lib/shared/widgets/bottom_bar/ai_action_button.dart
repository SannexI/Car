import 'package:flutter/material.dart';

class AiActionButton extends StatelessWidget {
  final VoidCallback? onTap;

  const AiActionButton({
    super.key,
    this.onTap
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF2B6BFF),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2B6BFF).withOpacity(0.35),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: const Icon(
          Icons.mic_none_rounded,
          color: Colors.white,
          size:30,
        ),
      ),
    );
  }
}