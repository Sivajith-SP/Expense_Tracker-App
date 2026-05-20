import 'package:firebase_auth/firebase_auth.dart';
import '../models/expense_model.dart';
import 'firestore_service.dart';

class ExpenseService {
  final _auth = FirebaseAuth.instance;
  final _firestoreService = FirestoreService();

  String get uid => _auth.currentUser?.uid ?? "";

  // ADD EXPENSE
  Future<void> addExpense({
    required double amount,
    required String categoryName,
    required DateTime date,
    String? note,
  }) async {
    final currentUid = uid;
    if (currentUid.isEmpty) {
      throw Exception("Cannot add expense: User is not authenticated.");
    }
    await _firestoreService.addExpense(
      currentUid,
      amount: amount,
      categoryName: categoryName,
      date: date,
      note: note,
    );
  }

  // GET EXPENSES (ONLY CURRENT USER)
  Stream<List<ExpenseModel>> getExpenses() {
    final currentUid = uid;
    if (currentUid.isEmpty) {
      return Stream.value(<ExpenseModel>[]);
    }
    return _firestoreService.getExpensesStream(currentUid);
  }

  // DELETE
  Future<void> deleteExpense(String id) async {
    final currentUid = uid;
    if (currentUid.isEmpty) {
      throw Exception("Cannot delete expense: User is not authenticated.");
    }
    await _firestoreService.deleteExpense(currentUid, id);
  }
}