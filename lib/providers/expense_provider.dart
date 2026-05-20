import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/expense_model.dart';
import '../services/expense_service.dart';

class ExpenseProvider extends ChangeNotifier {
  final ExpenseService _expenseService = ExpenseService();
  final _auth = FirebaseAuth.instance;
  
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<List<ExpenseModel>>? _expenseSubscription;

  List<ExpenseModel> _expenses = [];
  bool _isLoading = true;
  bool _isInitialized = false;
  bool _isRefreshing = false;
  bool _hasError = false;

  List<ExpenseModel> get expenses => _expenses;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isRefreshing => _isRefreshing;
  bool get hasError => _hasError;

  ExpenseProvider() {
    _initAuthListener();
  }

  void _initAuthListener() {
    _authSubscription?.cancel();
    _authSubscription = _auth.authStateChanges().listen((firebaseUser) {
      debugPrint("[ExpenseProvider] Auth state changed: user exists = ${firebaseUser != null}");
      if (firebaseUser == null) {
        _cancelExpenseSubscription();
        _expenses = [];
        _isLoading = false;
        _isInitialized = false;
        _isRefreshing = false;
        _hasError = false;
        notifyListeners();
      } else {
        listenToExpenses();
      }
    });
  }

  void _cancelExpenseSubscription() {
    _expenseSubscription?.cancel();
    _expenseSubscription = null;
  }

  // LISTEN TO FIRESTORE STREAM
  void listenToExpenses() {
    _cancelExpenseSubscription();

    // In-memory cache: Only set isLoading to true on the very first load.
    // If already initialized, we do a silent background load to prevent blank flickering.
    if (!_isInitialized) {
      _isLoading = true;
    }
    _hasError = false;
    notifyListeners();

    final user = _auth.currentUser;
    if (user == null) {
      _expenses = [];
      _isLoading = false;
      _isInitialized = false;
      _isRefreshing = false;
      notifyListeners();
      return;
    }

    debugPrint("[ExpenseProvider] Starting expense stream listener for uid: ${user.uid}");
    _expenseSubscription = _expenseService.getExpenses().listen(
      (data) {
        _expenses = data;
        _isLoading = false;
        _isInitialized = true;
        _isRefreshing = false;
        _hasError = false;
        notifyListeners();
      },
      onError: (error) {
        debugPrint("[ExpenseProvider] Error in expense stream: $error");
        _isLoading = false;
        _isRefreshing = false;
        _hasError = true;
        notifyListeners();
      },
      cancelOnError: false,
    );
  }

  /// Silent background pull-to-refresh. Keep previous list intact in-memory.
  Future<void> refreshExpenses() async {
    if (_isRefreshing) return;
    _isRefreshing = true;
    _hasError = false;
    notifyListeners();
    
    listenToExpenses();
  }

  // ADD
  Future<void> addExpense({
    required double amount,
    required String categoryName,
    required DateTime date,
    String? note,
  }) async {
    try {
      await _expenseService.addExpense(
        amount: amount,
        categoryName: categoryName,
        date: date,
        note: note,
      );
    } catch (e) {
      debugPrint("[ExpenseProvider] Error adding expense: $e");
      rethrow;
    }
  }

  // DELETE
  Future<void> deleteExpense(String id) async {
    try {
      await _expenseService.deleteExpense(id);
    } catch (e) {
      debugPrint("[ExpenseProvider] Error deleting expense: $e");
      rethrow;
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _cancelExpenseSubscription();
    super.dispose();
  }
}