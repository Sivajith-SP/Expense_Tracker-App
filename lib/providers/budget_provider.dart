import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class BudgetProvider extends ChangeNotifier {
  double _budget = 0;

  double get budget => _budget;

  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  // LOAD BUDGET FROM FIRESTORE
  Future<void> loadBudget() async {
    final uid = _auth.currentUser!.uid;

    final doc = await _firestore.collection("users").doc(uid).get();

    _budget = (doc.data()?["monthlyBudget"] ?? 0).toDouble();

    notifyListeners();
  }

  // SET BUDGET TO FIRESTORE
  Future<void> setBudget(double value) async {
    final uid = _auth.currentUser!.uid;

    await _firestore.collection("users").doc(uid).update({
      "monthlyBudget": value,
    });

    _budget = value;
    notifyListeners();
  }
}