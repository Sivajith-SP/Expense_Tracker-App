import 'package:expense_tracker_app/providers/expense_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../services/expense_service.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final TextEditingController amountController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  final PageController _pageController = PageController();

  String? selectedCategory;
  DateTime selectedDate = DateTime.now();


  final List<Map<String, dynamic>> categories = [
    {"name": "Food", "icon": Icons.fastfood},
    {"name": "Transport", "icon": Icons.directions_car},
    {"name": "Bills", "icon": Icons.receipt_long},
    {"name": "Shopping", "icon": Icons.shopping_bag},
    {"name": "Health", "icon": Icons.local_hospital},
    {"name": "Entertainment", "icon": Icons.movie},
    {"name": "Education", "icon": Icons.school},
    {"name": "Subscriptions", "icon": Icons.subscriptions},
    {"name": "Recharge", "icon": Icons.bolt},
    {"name": "Travel", "icon": Icons.flight},
    {"name": "Fuel", "icon": Icons.local_gas_station},
    {"name": "Rent", "icon": Icons.home},
    {"name": "Gifts", "icon": Icons.card_giftcard},
    {"name": "Pets", "icon": Icons.pets},
    {"name": "Other", "icon": Icons.category},
  ];

  List<List<Map<String, dynamic>>> get pagedCategories {
    List<List<Map<String, dynamic>>> pages = [];

    for (int i = 0; i < categories.length; i += 9) {
      pages.add(
        categories.sublist(
          i,
          i + 9 > categories.length ? categories.length : i + 9,
        ),
      );
    }
    return pages;
  }

  void pickDate() async {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: AppColors.primary,
              onPrimary: Colors.white,
            ),

            dialogTheme: DialogThemeData(
              backgroundColor: isDark
                  ? const Color(0xFF1C1C1E)
                  : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  void addExpense() async {
    if (amountController.text.isEmpty || selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Fill all required fields",
            style: TextStyle(color: AppColors.primary),
          ),
          backgroundColor: Colors.white,
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }

    final amount = double.tryParse(amountController.text);

    if (amount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Enter valid amount",
            style: TextStyle(color: AppColors.textWhite),
          ),
          backgroundColor: AppColors.primary,
        ),
      );
      return;
    }

    try {
      await context.read<ExpenseProvider>().addExpense(
        amount: amount,
        categoryName: selectedCategory!,
        date: selectedDate,
        note: notesController.text.trim(),
      );

      amountController.clear();
      notesController.clear();

      setState(() {
        selectedCategory = null;
        selectedDate = DateTime.now();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Expense Added"),
          duration: Duration(seconds: 1),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    amountController.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        forceMaterialTransparency: true,
        title: const Text(
          "Add Expense",
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // AMOUNT
            sectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Amount",
                    style: TextStyle(fontSize: 16, fontWeight: .bold),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: InputDecoration(
                      prefixText: "₹ ",
                      hintText: "0.00",
                      filled: true,
                      fillColor: Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFF2C2C2E)
                          : const Color(0xFFF1F3F5), // light grey
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // CATEGORY
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 18),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness ==
                    Brightness.dark
                    ? Theme.of(context)
                    .colorScheme
                    .surfaceContainer // grey (dark)
                    : Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: AppColors.shadow,
              ),
              child: Column(
                mainAxisSize: .min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Category",
                    style: TextStyle(fontSize: 18, fontWeight: .bold),
                  ),
                  const SizedBox(height: 15),

                  SizedBox(
                    height: 240,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: pagedCategories.length,
                      itemBuilder: (context, pageIndex) {
                        final page = pagedCategories[pageIndex];

                        return GridView.builder(
                          padding: EdgeInsets.symmetric(horizontal: 4),
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: page.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                mainAxisSpacing: 10,
                                crossAxisSpacing: 10,
                                childAspectRatio: 1.6,
                              ),
                          itemBuilder: (context, index) {
                            final cat = page[index];
                            final isSelected = selectedCategory == cat["name"];

                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedCategory = cat["name"];
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? theme.colorScheme.primary.withValues(
                                    alpha: isDark ? 0.1 : 0.12,
                                  )
                                      : isDark
                                      ? const Color(0xFF2C2C2E)
                                      : const Color(0xFFF1F3F5),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color:  isSelected
                                        ? AppColors.primary
                                        : AppColors.primary.withValues(alpha: 0.1),
                                    width: isSelected ? 1.5 : 1,
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: .min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      cat["icon"],
                                      size: 18,
                                      color: isSelected
                                          ? AppColors.primary
                                          : Theme.of(context).colorScheme.onSurface,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      cat["name"],
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                        color: isSelected
                                            ? AppColors.primary
                                            : Theme.of(context).colorScheme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 10),

                  //SMOOTH ANIMATED DOTS
                  AnimatedBuilder(
                    animation: _pageController,
                    builder: (context, _) {
                      final page = _pageController.hasClients
                          ? (_pageController.page ??
                                _pageController.initialPage.toDouble())
                          : 0.0;

                      final activeIndex = page.round();

                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(pagedCategories.length, (
                          index,
                        ) {
                          final isActive = index == activeIndex;

                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeInOut,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: isActive ? 10 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? AppColors.primary
                                  : Colors.grey.shade400,
                              borderRadius: BorderRadius.circular(20),
                            ),
                          );
                        }),
                      );
                    },
                  ),
                ],
              ),
            ),

            // DATE
            sectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Date", style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 14),
                  GestureDetector(
                    onTap: pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color:   Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF2C2C2E) // 👈 lighter than card (perfect contrast)
                            : const Color(0xFFF1F3F5), // light grey
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            color: AppColors.primary,
                            size: 18,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              DateFormat("MMM dd, yyyy").format(selectedDate),
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios, size: 14),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // NOTES
            sectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Notes", style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 14),
                  TextField(
                    controller: notesController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: "Write something...",
                      filled: true,
                      fillColor:  Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFF2C2C2E) // 👈 lighter than card (perfect contrast)
                          : const Color(0xFFF1F3F5), // light grey
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: addExpense,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  "Add Expense",
                  style: TextStyle(color: AppColors.textWhite, fontSize: 16),
                ),
              ),
            ),

            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  //section widget
  Widget sectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness ==
            Brightness.dark
            ? Theme.of(context)
            .colorScheme
            .surfaceContainer // grey (dark)
            : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.shadow,
      ),
      child: child,
    );
  }
}
