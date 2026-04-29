import 'package:expense_tracker_app/core/utils/formatters.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class ExpenseSummaryCard extends StatelessWidget {
  final double totalSpent;
  final double budget;
  final int daysLeft;

  const ExpenseSummaryCard({
    super.key,
    required this.totalSpent,
    required this.budget,
    required this.daysLeft,
  });

  @override
  Widget build(BuildContext context) {
    final double remaining = (budget - totalSpent).clamp(0.0, double.infinity);
    final percent = budget == 0 ? 0.0 : (totalSpent / budget).clamp(0.0, 1.0);

    return Container(
      height: 210,
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TITLE + AMOUNT
          Text.rich(
            TextSpan(
              text: "Total Expense\n",
              style:  TextStyle(
                color: AppColors.textWhite,
                fontSize: 14,
              ),
              children: [
                TextSpan(
                  text: "${Formatters.currency(totalSpent)}",
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          // BUDGET + REMAINING
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Budget: ${Formatters.currency(budget)}",
                style: const TextStyle(color: AppColors.textWhite, fontSize: 14),
              ),
              Text(
                "Remaining: ${Formatters.currency(remaining)}",
                style: const TextStyle(color: AppColors.textWhite, fontSize: 14),
              ),
            ],
          ),

          const SizedBox(height: 15),

          // PROGRESS BAR
          LinearProgressIndicator(
            value: percent,
            minHeight: 14,
            backgroundColor: AppColors.secondary.withValues(alpha: 0.6),
            color: percent > 0.8
                ? AppColors.danger
                : percent > 0.5
                ? AppColors.warning
                : AppColors.success,
            borderRadius: BorderRadius.circular(20),
          ),

          const SizedBox(height: 12),

          // FOOTER TEXT
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "${(percent * 100).toStringAsFixed(1)}% used",
                style: const TextStyle(color: AppColors.textWhite, fontSize: 14),
              ),
              Text(
                "$daysLeft days left",
                style: const TextStyle(color: AppColors.textWhite, fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }
}