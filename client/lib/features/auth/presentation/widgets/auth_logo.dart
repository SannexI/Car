import 'package:flutter/material.dart';

class AuthLogo extends StatelessWidget {
  final double size;
  const AuthLogo({
    super.key,
    this.size = 150,
  });

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.garage_outlined,
      size: size,
      color: Colors.white.withOpacity(0.82),
    );
  }
}