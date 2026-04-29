import 'package:expense_tracker_app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class DaysLeftCard extends StatelessWidget {
  final int daysLeft;

  const DaysLeftCard({
    super.key,
    required this.daysLeft,
  });

  @override
  Widget build(BuildContext context) {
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
        mainAxisSize: .min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          //ICON
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.secondary.withValues(alpha: 0.2):AppColors.secondary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.calendar_month,
              color: AppColors.primary,
              size: 28,
            ),
          ),

          const SizedBox(height: 12),

          // TITLE
           Text(
            "Days Left",
            style: TextStyle(
              color: textSecondary,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 6),

          // VALUE
          Text(
            "$daysLeft days",
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}