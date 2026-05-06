import 'package:flutter/material.dart';

class ExpensePeriodFilter extends StatelessWidget {
  final String focusedMonthLabel;
  final bool canGoPrev;
  final bool canGoNext;
  final String selectedCategory;
  final VoidCallback onPrevTap;
  final VoidCallback onNextTap;
  final ValueChanged<String> onCategorySelected;

  const ExpensePeriodFilter({
    super.key,
    required this.focusedMonthLabel,
    required this.canGoPrev,
    required this.canGoNext,
    required this.selectedCategory,
    required this.onPrevTap,
    required this.onNextTap,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            _monthArrowButton(
              icon: Icons.chevron_left,
              onTap: canGoPrev ? onPrevTap : null,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF171717),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  focusedMonthLabel,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _monthArrowButton(
              icon: Icons.chevron_right,
              onTap: canGoNext ? onNextTap : null,
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _categoryChip('Все', 'all'),
              _categoryChip('Заправки', 'fuel'),
              _categoryChip('Сервис', 'service'),
              _categoryChip('Запчасти', 'parts'),
              _categoryChip('Прочее', 'other'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _categoryChip(String title, String value) {
    final isSelected = selectedCategory == value;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => onCategorySelected(value),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF2B33A8) : const Color(0xFF171717),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF2B33A8)
                  : Colors.white.withOpacity(0.06),
            ),
          ),
          child: Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _monthArrowButton({
    required IconData icon,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: const Color(0xFF171717),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: onTap == null ? Colors.white24 : Colors.white,
        ),
      ),
    );
  }
}