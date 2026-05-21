import 'package:flutter/material.dart';

enum GarageSummaryCardType {
  maintenance,
  expenses,
}

class GarageSummaryCard extends StatelessWidget {
  final GarageSummaryCardType type;

  final String? title;
  final String? subtitle;

  final double? amount;
  final String? monthLabel;

  final VoidCallback? onEditTap;
  final VoidCallback? onOpenTap;
  final VoidCallback? onPreviousTap;
  final VoidCallback? onNextTap;
  final VoidCallback? onChartTap;

  const GarageSummaryCard.maintenance({
    super.key,
    required this.title,
    required this.subtitle,
    this.onEditTap,
    this.onOpenTap,
  })  : type = GarageSummaryCardType.maintenance,
        amount = null,
        monthLabel = null,
        onPreviousTap = null,
        onNextTap = null,
        onChartTap = null;

  const GarageSummaryCard.expenses({
    super.key,
    required this.amount,
    required this.monthLabel,
    this.onPreviousTap,
    this.onNextTap,
    this.onChartTap,
  })  : type = GarageSummaryCardType.expenses,
        title = null,
        subtitle = null,
        onEditTap = null,
        onOpenTap = null;

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case GarageSummaryCardType.maintenance:
        return _buildMaintenanceCard();
      case GarageSummaryCardType.expenses:
        return _buildExpensesCard();
    }
  }

  Widget _buildMaintenanceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1C20),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: const Color(0xFF20232A),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.22),
                  ),
                ),
                child: const Icon(
                  Icons.priority_high_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(left: 36),
            child: Text(
              subtitle ?? '',
              textAlign: TextAlign.left,
              style: TextStyle(
                color: Colors.white.withOpacity(0.72),
                fontSize: 15,
                fontWeight: FontWeight.w500,
                height: 1.25,
              ),
            ),
          ),
          const SizedBox(height: 14),
          _smallActionButton(
            text: 'Открыть',
            onTap: onOpenTap,
            filled: true,
            fullWidth: true,
          ),
        ],
      ),
    );
  }

  Widget _buildExpensesCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1C20),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Расходы:',
            style: TextStyle(
              color: Colors.white.withOpacity(0.82),
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onPreviousTap,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.chevron_left_rounded,
                    color: Colors.white70,
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${_formatAmount(amount ?? 0)} ₽',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onChartTap,
                child: Container(
                  width: 64,
                  height: 56,
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        color: Colors.white.withOpacity(0.30),
                        width: 2,
                      ),
                    ),
                  ),
                  child: const Icon(
                    Icons.show_chart_rounded,
                    color: Colors.white,
                    size: 42,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onNextTap,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.white70,
                    size: 28,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            monthLabel ?? '',
            style: TextStyle(
              color: Colors.white.withOpacity(0.64),
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _smallActionButton({
    required String text,
    VoidCallback? onTap,
    bool filled = false,
    bool fullWidth = false,
  }) {
    return SizedBox(
      width: fullWidth ? double.infinity : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          height: 34,
          decoration: BoxDecoration(
            color: filled
                ? const Color(0xFF1D2248)
                : const Color(0xFF26282C),
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white.withOpacity(0.94),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  static String _formatAmount(double value) {
    final raw = value.toStringAsFixed(0);
    final buffer = StringBuffer();

    for (int i = 0; i < raw.length; i++) {
      final reversedIndex = raw.length - i;
      buffer.write(raw[i]);

      if (reversedIndex > 1 && reversedIndex % 3 == 1) {
        buffer.write(' ');
      }
    }

    return buffer.toString();
  }
}