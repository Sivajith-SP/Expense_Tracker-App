import 'package:expense_tracker_app/providers/expense_provider.dart';
import 'package:expense_tracker_app/screens/home/widgets/app_categories.dart';
import 'package:expense_tracker_app/screens/home/widgets/expense_summary_card.dart';
import 'package:expense_tracker_app/screens/search/search_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/budget_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/app_loading_coordinator.dart';
import '../../widgets/shimmers.dart';
import '../../widgets/transaction_tile.dart';
import '../../widgets/days_left_card.dart';
import '../../widgets/savings_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // No redundant fetches inside initState.
    // Auth listeners in providers handle automatic data loading upon authentication.
  }

  @override
  Widget build(BuildContext context) {
    final loadingCoordinator = context.watch<AppLoadingCoordinator>();

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: !loadingCoordinator.isInitialized
            ? const SafeArea(
                key: ValueKey('shimmer'),
                child: DashboardShimmer(),
              )
            : RefreshIndicator(
                key: const ValueKey('content'),
                color: AppColors.primary,
                onRefresh: () async {
                  await Future.wait([
                    context.read<BudgetProvider>().loadBudget(forceRefresh: true),
                    context.read<ExpenseProvider>().refreshExpenses(),
                    context.read<UserProvider>().loadUser(),
                  ]);
                },
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // APP BAR
                    SliverAppBar(
                      toolbarHeight: 10,
                      pinned: true,
                      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                      elevation: 0,
                      flexibleSpace: Container(
                        color: Theme.of(context).scaffoldBackgroundColor,
                      ),
                    ),

                    // MAIN CONTENT
                    SliverToBoxAdapter(
                      child: Consumer3<ExpenseProvider, BudgetProvider, UserProvider>(
                        builder: (
                          context,
                          expenseProvider,
                          budgetProvider,
                          userProvider,
                          child,
                        ) {
                          final expenses = expenseProvider.expenses;
                          final budget = budgetProvider.budget;
                          final user = userProvider.user;

                          final now = DateTime.now();

                          // TOTAL SPENT THIS MONTH
                          final totalSpent = expenses
                              .where(
                                (e) =>
                                    e.date.month == now.month &&
                                    e.date.year == now.year,
                              )
                              .fold(0.0, (sum, e) => sum + e.amount);

                          // DAYS LEFT
                          final lastDay = DateTime(now.year, now.month + 1, 0);
                          final daysLeft = lastDay.day - now.day;

                          final limited = expenses.take(5).toList();

                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // HEADER
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 28),

                                    //  USERNAME HERE
                                    RichText(
                                      text: TextSpan(
                                        style: TextStyle(
                                          fontSize: 26,
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onSurface,
                                        ),
                                        children: [
                                          const TextSpan(text: "Hello, "),
                                          TextSpan(
                                            text: user?.name ?? "User",
                                            style: TextStyle(
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.onSurface,
                                            ),
                                          ),
                                          const TextSpan(text: " 👋"),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text("Here's your spending overview"),
                                  ],
                                ),

                                const SizedBox(height: 22),

                                // SUMMARY CARD
                                ExpenseSummaryCard(
                                  totalSpent: totalSpent,
                                  budget: budget,
                                  daysLeft: daysLeft,
                                ),

                                const SizedBox(height: 22),

                                // SAVINGS + DAYS LEFT
                                Row(
                                  children: [
                                    Expanded(
                                      child: SavingsCard(
                                        savings: budget - totalSpent,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(child: DaysLeftCard(daysLeft: daysLeft)),
                                  ],
                                ),

                                const SizedBox(height: 18),

                                // HEADER
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      "Recent Transactions",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => const SearchScreen(),
                                          ),
                                        );
                                      },
                                      child: const Text(
                                        "See All",
                                        style: TextStyle(color: AppColors.primary),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 15),

                                // TRANSACTIONS
                                if (expenses.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.all(40),
                                    child: Center(child: Text("No transactions yet")),
                                  )
                                else
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? Theme.of(
                                              context,
                                            ).colorScheme.surfaceContainer
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(24),
                                      boxShadow: AppColors.shadow,
                                    ),
                                    child: Column(
                                      children: List.generate(limited.length, (
                                        index,
                                      ) {
                                        final expense = limited[index];

                                        return Padding(
                                          padding: EdgeInsets.only(
                                            bottom: index == limited.length - 1
                                                ? 0
                                                : 12,
                                          ),
                                          child: TransactionTile(
                                            title: expense.categoryName,
                                            date: DateFormat(
                                              "dd MMM yyyy",
                                            ).format(expense.date),
                                            amount:
                                                "₹${expense.amount.toStringAsFixed(0)}",
                                            icon: AppCategories.getIcon(
                                              expense.categoryName,
                                            ),
                                          ),
                                        );
                                      }),
                                    ),
                                  ),

                                const SizedBox(height: 110),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
