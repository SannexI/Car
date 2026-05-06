import 'package:flutter/material.dart';

class DrawerMenuItem extends StatefulWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isDanger;
  final bool isLast;

  const DrawerMenuItem({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.isDanger = false,
    this.isLast = false,
  });

  @override
  State<DrawerMenuItem> createState() => _DrawerMenuItemState();
}

class _DrawerMenuItemState extends State<DrawerMenuItem> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final Color mainColor =
        widget.isDanger ? const Color(0xFFFF6A63) : Colors.white;

    final Color pressedBackgroundColor = widget.isDanger
        ? const Color(0xFFFF6A63).withOpacity(0.10)
        : Colors.white.withOpacity(0.07);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 3,
          ),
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
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: _isPressed
                    ? pressedBackgroundColor
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    widget.icon,
                    color: mainColor,
                    size: 22,
                  ),

                  const SizedBox(width: 12),

                  Text(
                    widget.title,
                    style: TextStyle(
                      color: mainColor,
                      fontSize: 15,
                      fontWeight:
                          _isPressed ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        if (!widget.isLast)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              height: 1,
              width: double.infinity,
              color: Colors.white.withOpacity(0.06),
            ),
          ),
      ],
    );
  }
}