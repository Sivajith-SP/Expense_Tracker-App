import 'package:expense_tracker_app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import '../core/utils/formatters.dart';

class SavingsCard extends StatelessWidget {
  final double savings;

  const SavingsCard({
    super.key,
    required this.savings,
  });

  @override
  Widget build(BuildContext context) {
    final isNegative = savings < 0;

    final color = isNegative ? Colors.red : Colors.green;
    final textSecondary = Theme.of(context).textTheme.bodySmall!.color;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:  Theme.of(context).brightness == Brightness.dark
            ? Theme.of(context).colorScheme.surfaceContainer // grey (dark)
            : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.shadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // ICON
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark
                  ? color.withValues(alpha: 0.2)
                  : color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isNegative
                  ? Icons.warning_amber_rounded
                  : Icons.account_balance_wallet,
              color: color,
              size: 28,
            ),
          ),

          const SizedBox(height: 12),

          // TITLE
          Text(
            isNegative ? "Over Budget" : "Savings",
            style: TextStyle(
              color: textSecondary,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 6),

          // VALUE
          Text(
            Formatters.currency(savings.abs()),
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}