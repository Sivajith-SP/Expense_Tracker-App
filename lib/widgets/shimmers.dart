import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../core/constants/app_colors.dart';

/// A premium, highly customizable generic Shimmer Block.
class ShimmerBlock extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry? margin;

  const ShimmerBlock({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8.0,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final baseColor = isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE2E8F0);
    final highlightColor = isDark ? const Color(0xFF3A3A3C) : const Color(0xFFF1F5F9);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Container(
        width: width,
        height: height,
        margin: margin,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

/// Shimmer loader for the primary Expense Summary Card (height 210)
class SummaryCardShimmer extends StatelessWidget {
  const SummaryCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      height: 210,
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.shadow,
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Total Expense Title Shimmer
          const ShimmerBlock(width: 100, height: 14, borderRadius: 4),
          const SizedBox(height: 8),
          
          // Large Amount Shimmer
          const ShimmerBlock(width: 180, height: 32, borderRadius: 6),
          const SizedBox(height: 24),

          // Budget + Remaining Row Shimmer
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ShimmerBlock(width: 120, height: 14, borderRadius: 4),
              ShimmerBlock(width: 120, height: 14, borderRadius: 4),
            ],
          ),
          const SizedBox(height: 20),

          // Progress Bar Shimmer
          const ShimmerBlock(width: double.infinity, height: 14, borderRadius: 7),
          const SizedBox(height: 16),

          // Footer Row Shimmer
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ShimmerBlock(width: 60, height: 14, borderRadius: 4),
              ShimmerBlock(width: 80, height: 14, borderRadius: 4),
            ],
          ),
        ],
      ),
    );
  }
}

/// Shimmer loader that mimics a single Transaction List Tile
class ExpenseTileShimmer extends StatelessWidget {
  const ExpenseTileShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.shadow,
      ),
      child: const Row(
        children: [
          // Leading circular avatar shimmer (46x46)
          ShimmerBlock(width: 46, height: 46, borderRadius: 23),
          SizedBox(width: 16),
          
          // Title + Date column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBlock(width: 120, height: 15, borderRadius: 4),
                SizedBox(height: 6),
                ShimmerBlock(width: 80, height: 11, borderRadius: 3),
              ],
            ),
          ),
          
          // Trailing Amount shimmer
          ShimmerBlock(width: 65, height: 15, borderRadius: 4),
        ],
      ),
    );
  }
}

/// Shimmer loader representing a single side-by-side stats container (Savings / Days Left Card)
class MiniCardShimmer extends StatelessWidget {
  const MiniCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.shadow,
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Circular icon block (52x52)
          ShimmerBlock(width: 52, height: 52, borderRadius: 26),
          SizedBox(height: 14),
          
          // Title block
          ShimmerBlock(width: 80, height: 12, borderRadius: 4),
          SizedBox(height: 8),
          
          // Value block
          ShimmerBlock(width: 60, height: 16, borderRadius: 4),
        ],
      ),
    );
  }
}

/// Shimmer loader for Profile Stat Card (Analytics Placeholder)
class AnalyticsShimmer extends StatelessWidget {
  const AnalyticsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.shadow,
      ),
      child: const Column(
        children: [
          // Circle Avatar Icon
          ShimmerBlock(width: 42, height: 42, borderRadius: 21),
          SizedBox(height: 12),
          
          // Stat title
          ShimmerBlock(width: 70, height: 11, borderRadius: 3),
          SizedBox(height: 6),
          
          // Stat value
          ShimmerBlock(width: 90, height: 15, borderRadius: 4),
        ],
      ),
    );
  }
}

/// Full home screen skeleton dashboard layout
class DashboardShimmer extends StatelessWidget {
  const DashboardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            
            // Greetings Title Shimmers
            const ShimmerBlock(width: 140, height: 26, borderRadius: 6),
            const SizedBox(height: 8),
            const ShimmerBlock(width: 210, height: 14, borderRadius: 4),
            const SizedBox(height: 24),

            // Primary Summary Card
            const SummaryCardShimmer(),
            const SizedBox(height: 24),

            // Side-by-Side Savings and Days Left mini-cards
            const Row(
              children: [
                Expanded(child: MiniCardShimmer()),
                SizedBox(width: 12),
                Expanded(child: MiniCardShimmer()),
              ],
            ),
            const SizedBox(height: 24),

            // Recent Transactions Header Row
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ShimmerBlock(width: 160, height: 18, borderRadius: 4),
                ShimmerBlock(width: 60, height: 14, borderRadius: 4),
              ],
            ),
            const SizedBox(height: 16),

            // List of Transactions Tiles Skeletons
            ...List.generate(3, (_) => const ExpenseTileShimmer()),
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }
}

/// Full Settings screen skeleton layout
class SettingsShimmer extends StatelessWidget {
  const SettingsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          
          // Centered Profile details
          Center(
            child: Column(
              children: [
                // Profile avatar ring (84x84)
                const ShimmerBlock(width: 84, height: 84, borderRadius: 42),
                const SizedBox(height: 12),
                
                // Name
                const ShimmerBlock(width: 150, height: 20, borderRadius: 4),
                const SizedBox(height: 6),
                
                // Email
                const ShimmerBlock(width: 200, height: 12, borderRadius: 3),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Double Stats Cards Row
          const Row(
            children: [
              Expanded(child: AnalyticsShimmer()),
              SizedBox(width: 12),
              Expanded(child: AnalyticsShimmer()),
            ],
          ),
          const SizedBox(height: 24),

          // Budget Container Shimmer (replicates Monthly Budget Card)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: AppColors.shadow,
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ShimmerBlock(width: 120, height: 14, borderRadius: 4),
                    ShimmerBlock(width: 60, height: 14, borderRadius: 4),
                  ],
                ),
                SizedBox(height: 12),
                ShimmerBlock(width: 140, height: 22, borderRadius: 5),
                SizedBox(height: 8),
                ShimmerBlock(width: 180, height: 12, borderRadius: 3),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Settings List Tiles Container Shimmer
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: AppColors.shadow,
            ),
            child: Column(
              children: List.generate(4, (index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      const ShimmerBlock(width: 38, height: 38, borderRadius: 19),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: ShimmerBlock(width: 110, height: 14, borderRadius: 4),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 14,
                        color: Colors.grey.shade400,
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 120),
        ],
      ),
    );
  }
}
