import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'expense_provider.dart';
import 'budget_provider.dart';
import 'user_provider.dart';

/// Centralized coordinator to manage app-wide initialization state.
/// Ensures we wait for Firebase initialize, auth restore, and initial Firestore fetches
/// (Profile, Budget, and active Expense stream) before removing the initial shimmer state.
class AppLoadingCoordinator extends ChangeNotifier {
  bool _isInitialized = false;

  /// Returns true once the initial fetch from all active providers is completed.
  bool get isInitialized => _isInitialized;

  void update({
    required ExpenseProvider expenseProvider,
    required BudgetProvider budgetProvider,
    required UserProvider userProvider,
  }) {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) {
      // If no authenticated user exists, onboarding/login can render immediately.
      if (!_isInitialized) {
        _isInitialized = true;
        notifyListeners();
      }
      return;
    }

    // Check if all active providers have loaded their initial payloads from Firestore.
    final allInitialized = expenseProvider.isInitialized &&
        budgetProvider.isInitialized &&
        userProvider.isInitialized;

    if (allInitialized && !_isInitialized) {
      debugPrint("[AppLoadingCoordinator] All active providers initialized successfully!");
      _isInitialized = true;
      notifyListeners();
    }
  }

  /// Reset the initialization state (useful on user logout).
  void reset() {
    debugPrint("[AppLoadingCoordinator] Resetting initialization state.");
    _isInitialized = false;
    notifyListeners();
  }
}
