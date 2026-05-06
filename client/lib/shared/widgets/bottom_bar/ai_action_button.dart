import 'package:flutter/material.dart';

class AiActionButton extends StatefulWidget {
  final VoidCallback onTap;

  const AiActionButton({
    super.key,
    required this.onTap,
  });

  @override
  State<AiActionButton> createState() => _AiActionButtonState();
}

class _AiActionButtonState extends State<AiActionButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final scale = _isPressed ? 0.94 : _isHovered ? 1.04 : 1.0;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        setState(() {
          _isHovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          _isHovered = false;
          _isPressed = false;
        });
      },
      child: GestureDetector(
        onTapDown: (_) {
          setState(() {
            _isPressed = true;
          });
        },
        onTapCancel: () {
          setState(() {
            _isPressed = false;
          });
        },
        onTapUp: (_) {
          setState(() {
            _isPressed = false;
          });

          widget.onTap();
        },
        child: AnimatedScale(
          scale: scale,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                center: Alignment.center,
                radius: 0.9,
                colors: [
                  Color(0xFF4C3DDB),
                  Color(0xFF2A227D),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4D72FF).withOpacity(
                    _isHovered ? 0.78 : 0.58,
                  ),
                  blurRadius: _isHovered ? 30 : 24,
                  spreadRadius: _isHovered ? 3 : 2,
                  offset: const Offset(0, 6),
                ),
              ],
              border: Border.all(
                color: const Color(0xFF5D6BFF).withOpacity(
                  _isHovered ? 0.70 : 0.45,
                ),
                width: 1.2,
              ),
            ),
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: _isPressed
                      ? const Color(0xFFDAD6FF)
                      : const Color(0xFFEDEBFF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.keyboard_voice_rounded,
                  color: Color(0xFF2A227D),
                  size: 21,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}