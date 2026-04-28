import 'package:flutter/material.dart';

class DiagnosticStatusChip extends StatelessWidget {
  final String label; 
  final Color color;

  const DiagnosticStatusChip({
    super.key,
    required  this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.45),
        ),
      ),
      child: Text(
        label, 
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}