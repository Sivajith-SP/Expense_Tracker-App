import 'package:expense_tracker_app/core/utils/formatters.dart';
import 'package:expense_tracker_app/models/expense_model.dart';
import 'package:expense_tracker_app/services/expense_service.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/budget_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/auth_service.dart';
import 'edit_profile_screen.dart';
import '../../widgets/shimmers.dart';

class SettingsScreen extends StatefulWidget {

  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String version = "";

  @override
  void initState() {
    super.initState();
    loadAppInfo();
  }

  Future<void> loadAppInfo() async {
    final info = await PackageInfo.fromPlatform();

    print("Version from package: ${info.version}");

    setState(() {
      version = info.version;
    });
  }

  final AuthService auth = AuthService();

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final user = userProvider.user;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        forceMaterialTransparency: true,
        title: const Text(
          "Settings",
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER + PROFILE
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                Center(
                  child: Column(
                    children: [
                      //profile avatar
                      _profileAvatar(context,user?.name),
                      const SizedBox(height: 12),
                      //name+email
                      Text(
                        user?.name ?? "user",
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user?.email ?? "",
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // STATS
            StreamBuilder<List<ExpenseModel>>(
              stream: ExpenseService().getExpenses(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Row(
                    children: [
                      Expanded(child: AnalyticsShimmer()),
                      SizedBox(width: 12),
                      Expanded(child: AnalyticsShimmer()),
                    ],
                  );
                }

                final expenses = snapshot.data!;
                final now = DateTime.now();

                final totalSpent = expenses
                    .where(
                      (e) =>
                          e.date.month == now.month && e.date.year == now.year,
                    )
                    .fold(0.0, (sum, e) => sum + e.amount);

                final budget = context.watch<BudgetProvider>().budget;

                final savings = budget - totalSpent;
                final isNegative = savings < 0;

                return Row(
                  children: [
                    Expanded(
                      child: _profileStatCard(
                        context,
                        title: "Total Spent",
                        value: Formatters.currency(totalSpent),
                        icon: Icons.arrow_upward_outlined,
                        color: Colors.red,
                        valueColor: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _profileStatCard(
                        context,
                        title: isNegative ? "Over Budget" : "Saved",
                        value: Formatters.currency(savings.abs()),
                        icon: isNegative
                            ? Icons.warning_amber_rounded
                            : Icons.account_balance_wallet,
                        color: isNegative ? Colors.red : Colors.green,
                        valueColor: isNegative
                            ? Colors.red
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 24),

            // BUDGET CARD
            _budgetCard(context),

            const SizedBox(height: 24),

            // SETTINGS LIST
            Container(
              padding: const EdgeInsets.all(14),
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
                children: [
                  _tile(
                    context,
                    Icons.person,
                    "Edit Profile",
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const EditProfileScreen(),
                        ),
                      );

                      if (result == true) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text("Profile Updated"),
                            behavior: SnackBarBehavior.floating,
                            margin: const EdgeInsets.all(16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                  ),
                  _divider(),

                  // _tile(context, Icons.lock, "Change Password"),
                  // _divider(),
                  //
                  // _tile(context, Icons.notifications, "Notifications"),
                  // _divider(),
                  //
                  // _tile(context, Icons.dark_mode, "Dark Mode"),
                  // _divider(),
                  //
                  // _tile(context, Icons.warning_amber, "Budget Alerts"),
                  // _divider(),
                  //
                  // _tile(context, Icons.help_outline, "Help & Support"),
                  // _divider(),

                  GestureDetector(
                    onTap: () async {
                      final confirm = await showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text("Logout"),
                          content: const Text(
                            "Are you sure you want to logout?",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text(
                                "Cancel",
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text(
                                "Logout",
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        await auth.logout();

                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          "/login",
                          (route) => false,
                        );
                      }
                    },
                    child: _tile(
                      context,
                      Icons.logout,
                      "Logout",
                      isLogout: true,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 35),

            // APP INFO
            Center(
              child: Column(
                children: [
                  Text(
                    "ExpenTap",
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    version.isEmpty ? "Version 1.0.0" : "Version $version",
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 130),
          ],
        ),
      ),
    );
  }

  Widget _profileAvatar(BuildContext context,String? name) {
    final initial = (name != null && name.isNotEmpty)
        ? name[0].toUpperCase()
        : "U";

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.6),
            AppColors.primary,
          ],
        ),
      ),
      child: CircleAvatar(
        radius: 42,
        backgroundColor: Theme.of(context).colorScheme.surface,
        child: Text(
          initial,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }

  // STAT CARD
  Widget _profileStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    Color? valueColor,
  }) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness ==
            Brightness.dark
            ? Theme.of(context)
            .colorScheme
            .surfaceContainer // grey (dark)
            : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.shadow,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: valueColor ?? textColor,
            ),
          ),
        ],
      ),
    );
  }

  // TILE
  Widget _tile(
    BuildContext context,
    IconData icon,
    String title, {
    bool isLogout = false,
    VoidCallback? onTap,
  }) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isLogout
                    ? Colors.red.withValues(alpha: 0.1)
                    : AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 18,
                color: isLogout ? Colors.red : AppColors.primary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isLogout ? Colors.red : textColor,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  //Divider widget
  Widget _divider() {
    return Divider(height: 10, color: Colors.grey.withValues(alpha: 0.15));
  }

  // BUDGET CARD
  Widget _budgetCard(BuildContext context) {
    final budget = context.watch<BudgetProvider>().budget;

    return Container(
      padding: const EdgeInsets.all(18),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Monthly Budget",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () async {
                  final controller = TextEditingController();

                  await showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        title: const Text("Set Monthly Budget"),

                        content: TextField(
                          controller: controller,
                          keyboardType: TextInputType.number,
                          autofocus: true,
                          decoration: InputDecoration(
                            hintText: "Enter amount",
                            prefixText: "₹ ",
                            filled: true,
                            fillColor: Colors.grey.withOpacity(0.08),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),

                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text(
                              "Cancel",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),

                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () async {
                              final value = double.tryParse(controller.text);

                              if (value == null || value <= 0) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Enter valid amount"),
                                  ),
                                );
                                return;
                              }

                              final provider = context.read<BudgetProvider>();
                              await provider.setBudget(value);

                              Navigator.pop(context);
                            },
                            child: const Text(
                              "Save",
                              style: TextStyle(color: AppColors.textWhite),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
                child: Text(
                  "Update",
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            Formatters.currency(budget),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 6),

          Text(
            "Your monthly spending limit",
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}
