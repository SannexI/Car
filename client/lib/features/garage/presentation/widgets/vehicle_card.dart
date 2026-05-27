import 'package:flutter/material.dart';

import '../../domain/entities/vehicle.dart';

class VehicleCard extends StatelessWidget {
  final Vehicle vehicle;
  final String vehicleImagePath;
  final String backgroundImagePath;
  final int vehiclesCount;
  final int currentVehicleIndex;
  final VoidCallback onPreviousTap;
  final VoidCallback onNextTap;
  final VoidCallback onImageTap;

  const VehicleCard({
    super.key,
    required this.vehicle,
    required this.vehicleImagePath,
    required this.backgroundImagePath,
    required this.vehiclesCount,
    required this.currentVehicleIndex,
    required this.onPreviousTap,
    required this.onNextTap,
    required this.onImageTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;

            final double cardHeight = width < 700 ? 400 : 360;
            final double carHeight = width < 700 ? 300 : 220;
            final double titleFontSize = width < 450 ? 25 : 30;
            final double arrowSize = width < 450 ? 38 : 48;
            final double arrowIconSize = width < 450 ? 28 : 34;
            final double shadowWidth = width < 450 ? 170 : 250;

            return Container(
              height: cardHeight,
              width: double.infinity,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF141414) : colors.surface,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.28 : 0.12),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        backgroundImagePath,
                        fit: BoxFit.cover,
                        alignment: Alignment.bottomCenter,
                      ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              const Color(0xFF07111F).withOpacity(0.70),
                              const Color(0xFF081322).withOpacity(0.22),
                              Colors.black.withOpacity(0.12),
                              Colors.black.withOpacity(0.68),
                            ],
                            stops: const [0.0, 0.30, 0.62, 1.0],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 16,
                      left: 16,
                      right: 16,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${vehicle.brand} ${vehicle.model} ${vehicle.year}',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: titleFontSize,
                              fontWeight: FontWeight.w800,
                              height: 1,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  'VIN: ${vehicle.vin}',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.86),
                                    fontSize: 13,
                                    fontStyle: FontStyle.italic,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.80),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 42,
                      child: GestureDetector(
                        onTap: onImageTap,
                        child: SizedBox(
                          height: carHeight + 26,
                          child: Stack(
                            alignment: Alignment.bottomCenter,
                            children: [
                              Positioned(
                                bottom: 10,
                                child: Container(
                                  width: shadowWidth,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.42),
                                    borderRadius: BorderRadius.circular(100),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.46),
                                        blurRadius: 18,
                                        spreadRadius: 8,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 12,
                                child: Image.asset(
                                  vehicleImagePath,
                                  height: carHeight,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) {
                                    return Icon(
                                      Icons.directions_car_filled_rounded,
                                      color: Colors.white.withOpacity(0.54),
                                      size: 120,
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      bottom: 74,
                      child: _arrowButton(
                        icon: Icons.chevron_left_rounded,
                        size: arrowSize,
                        iconSize: arrowIconSize,
                        onTap: onPreviousTap,
                      ),
                    ),
                    Positioned(
                      right: 12,
                      bottom: 74,
                      child: _arrowButton(
                        icon: Icons.chevron_right_rounded,
                        size: arrowSize,
                        iconSize: arrowIconSize,
                        onTap: onNextTap,
                      ),
                    ),
                    Positioned(
                      right: 16,
                      bottom: 14,
                      child: GestureDetector(
                        onTap: onImageTap,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.45),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.16),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.photo_library_outlined,
                                color: Colors.white,
                                size: 15,
                              ),
                              SizedBox(width: 5),
                              Text(
                                'Выбрать фото',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (vehiclesCount > 1)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 16,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            vehiclesCount,
                            (index) {
                              final isActive = index == currentVehicleIndex;

                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                width: isActive ? 18 : 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.34),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _arrowButton({
    required IconData icon,
    required double size,
    required double iconSize,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(size / 2),
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.30),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withOpacity(0.12),
          ),
        ),
        child: Icon(
          icon,
          color: Colors.white.withOpacity(0.96),
          size: iconSize,
        ),
      ),
    );
  }
}