import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/expense_provider.dart';
import '../../screens/home/widgets/app_categories.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/shimmers.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String query = "";
  String selectedFilter = "all";
  String selectedCategory = "All";

  void _openCategoryFilter() {
    final theme = Theme.of(context);
    final categories = [
      "All",
      ...AppCategories.list.map((e) => e["name"] as String),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: categories.map((c) {
                final isSelected = selectedCategory == c;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withValues(alpha: 0.08)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),

                    //  ICON
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? theme.colorScheme.primary.withValues(alpha: 0.15)
                            : theme.colorScheme.surface,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        c == "All"
                            ? Icons.grid_view_rounded
                            : AppCategories.getIcon(c),
                        color: isSelected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface.withValues(alpha: 0.6),
                        size: 18,
                      ),
                    ),

                    //  TEXT
                    title: Text(
                      c,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: isSelected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface,
                      ),
                    ),

                    // TICK
                    trailing: isSelected
                        ? Icon(
                            Icons.check_circle,
                            color: AppColors.primary,
                            size: 20,
                          )
                        : null,

                    onTap: () {
                      setState(() => selectedCategory = c);
                      Navigator.pop(context);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final provider = context.watch<ExpenseProvider>();
    final expenses = provider.expenses;
    final now = DateTime.now();

    //  FILTER + SORT
    final filtered = expenses.where((e) {
      final q = query.toLowerCase();

      final matchesSearch =
          e.categoryName.toLowerCase().contains(q) ||
          (e.note ?? "").toLowerCase().contains(q);

      bool matchesFilter = true;

      if (selectedFilter == "month") {
        matchesFilter = e.date.month == now.month && e.date.year == now.year;
      } else if (selectedFilter == "week") {
        final weekAgo = now.subtract(const Duration(days: 7));
        matchesFilter = e.date.isAfter(weekAgo);
      } else if (selectedFilter == "high") {
        matchesFilter = e.amount > 500;
      }

      //  CATEGORY FILTER
      bool matchesCategory = true;
      if (selectedCategory != "All") {
        matchesCategory =
            e.categoryName.toLowerCase() == selectedCategory.toLowerCase();
      }

      return matchesSearch && matchesFilter && matchesCategory;
    }).toList()..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Search", style: TextStyle(fontWeight: .w500)),
        forceMaterialTransparency: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            onPressed: _openCategoryFilter,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //  SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (value) => setState(() => query = value),
              decoration: InputDecoration(
                hintText: "Search expenses...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Theme.of(context).brightness ==
                    Brightness.dark
                    ? Theme.of(context)
                    .colorScheme
                    .surfaceContainer // grey (dark)
                    : Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          //  FILTERS
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _filterChip("All", "all"),
                _filterChip("This Month", "month"),
                _filterChip("Last 7 Days", "week"),
                _filterChip("> ₹500", "high"),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Expanded(
            child: provider.isLoading
                ? ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: 6,
                    itemBuilder: (context, index) => const ExpenseTileShimmer(),
                  )
                : filtered.isEmpty
                    ? const Center(child: Text("No results found"))
                    : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final e = filtered[index];

                      final currentDate = DateFormat(
                        "yyyy-MM-dd",
                      ).format(e.date);
                      final prevDate = index == 0
                          ? null
                          : DateFormat(
                              "yyyy-MM-dd",
                            ).format(filtered[index - 1].date);

                      final showDivider = currentDate != prevDate;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (showDivider)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: _dateDivider(e.date),
                            ),

                          //  SWIPE STARTS HERE
                          Dismissible(
                            key: ValueKey(e.id),
                            direction: DismissDirection.endToStart,

                            confirmDismiss: (_) async {
                              return await showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text("Delete Expense"),
                                  content: const Text(
                                    "Are you sure you want to delete this expense?",
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text("Cancel",style: TextStyle(color: Colors.grey),),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: const Text("Delete",style: TextStyle(color: Colors.red),),
                                    ),
                                  ],
                                ),
                              );
                            },

                            onDismissed: (_) async {
                              final provider = context.read<ExpenseProvider>();

                              await provider.deleteExpense(e.id);

                              if (!mounted) return;

                              Future.delayed(
                                const Duration(milliseconds: 300),
                                () {
                                  if (!mounted) return;

                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      const SnackBar(
                                        content: Text("Expense deleted"),
                                        behavior: SnackBarBehavior.floating,
                                        duration: Duration(seconds: 2),
                                        margin: EdgeInsets.all(16),
                                      ),
                                    );
                                },
                              );
                            },

                            background: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                              ),
                            ),

                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Theme.of(context).brightness ==
                                    Brightness.dark
                                    ? Theme.of(context)
                                    .colorScheme
                                    .surfaceContainer // grey (dark)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: AppColors.secondary.withValues(
                                            alpha: 0.1,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          AppCategories.getIcon(e.categoryName),
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              e.categoryName,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              DateFormat(
                                                "dd MMM yyyy",
                                              ).format(e.date),
                                              style: const TextStyle(
                                                color: AppColors.textSecondary,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        "₹${e.amount.toStringAsFixed(0)}",
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),



                                  if (e.note != null && e.note!.isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? const Color(0xFF2C2C2E)
                                            : const Color(0xFFF1F3F5),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(2.0),
                                            child: const Icon(
                                              Icons.notes,
                                              size: 16,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: _highlightText(
                                              context,
                                              e.note!,
                                              query,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  //filter chip
  Widget _filterChip(String label, String value) {
    final isSelected = selectedFilter == value;
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () {
        setState(() => selectedFilter = value);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.12)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : theme.dividerColor.withValues(alpha: 0.3),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }

  //Date Divider
  Widget _dateDivider(DateTime date) {
    final now = DateTime.now();

    String label;

    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      label = "Today";
    } else if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day - 1) {
      label = "Yesterday";
    } else {
      label = DateFormat("MMM dd, yyyy").format(date);
    }

    return Row(
      children: [
        Expanded(child: Divider(color: Colors.grey.withValues(alpha: 0.3))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(child: Divider(color: Colors.grey.withValues(alpha: 0.3))),
      ],
    );
  }
}

//search highlight
Widget _highlightText(BuildContext context, String text, String query) {
  final baseStyle = TextStyle(
    fontSize: 14, //
    color: Theme.of(context).colorScheme.onSurface,
    height: 1.4, //
  );

  if (query.isEmpty) {
    return Text(text, style: baseStyle);
  }

  final lowerText = text.toLowerCase();
  final lowerQuery = query.toLowerCase();

  final spans = <TextSpan>[];
  int start = 0;

  while (true) {
    final index = lowerText.indexOf(lowerQuery, start);

    if (index < 0) {
      spans.add(TextSpan(text: text.substring(start)));
      break;
    }

    if (index > start) {
      spans.add(TextSpan(text: text.substring(start, index)));
    }

    spans.add(
      TextSpan(
        text: text.substring(index, index + query.length),
        style: baseStyle.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    start = index + query.length;
  }

  return RichText(
    text: TextSpan(style: baseStyle, children: spans),
  );
}
