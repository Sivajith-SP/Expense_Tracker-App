import 'package:flutter/material.dart';
import '../models/expense_model.dart';
import '../services/expense_service.dart';

class ExpenseProvider extends ChangeNotifier {
  final ExpenseService _expenseService = ExpenseService();

  List<ExpenseModel> _expenses = [];
  bool _isLoading = true;

  List<ExpenseModel> get expenses => _expenses;
  bool get isLoading => _isLoading;

  //  LISTEN TO FIRESTORE STREAM
  void listenToExpenses() {
    _expenseService.getExpenses().listen((data) {
      _expenses = data;
      _isLoading = false;
      notifyListeners();
    });
  }

  //  ADD
  Future<void> addExpense({
    required double amount,
    required String categoryName,
    required DateTime date,
    String? note,
  }) async {
    await _expenseService.addExpense(
      amount: amount,
      categoryName: categoryName,
      date: date,
      note: note,
    );
  }

  //  DELETE
  Future<void> deleteExpense(String id) async {
    await _expenseService.deleteExpense(id);
  }
}