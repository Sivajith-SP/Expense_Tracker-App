import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/expense_model.dart';

class ExpenseService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get uid => _auth.currentUser!.uid;

  // ADD EXPENSE
  Future<void> addExpense({
    required double amount,
    required String categoryName,
    required DateTime date,
    String? note,
  }) async {
    await _firestore
        .collection("users")
        .doc(uid)
        .collection("expenses")
        .add({
      "amount": amount,
      "categoryName": categoryName,
      "note": note ?? "",
      "date": Timestamp.fromDate(date),
      "createdAt": Timestamp.now(),
    });
  }

  // GET EXPENSES (ONLY CURRENT USER)
  Stream<List<ExpenseModel>> getExpenses() {
    return _firestore
        .collection("users")
        .doc(uid)
        .collection("expenses")
        .orderBy("createdAt", descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ExpenseModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // DELETE
  Future<void> deleteExpense(String id) async {
    await _firestore
        .collection("users")
        .doc(uid)
        .collection("expenses")
        .doc(id)
        .delete();
  }
}