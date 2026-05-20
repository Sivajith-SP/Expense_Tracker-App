import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';

class BudgetProvider extends ChangeNotifier {
  double _budget = 0;
  double get budget => _budget;

  final _auth = FirebaseAuth.instance;
  final _firestoreService = FirestoreService();
  StreamSubscription<User?>? _authSubscription;

  bool _isLoading = true;
  bool _isInitialized = false;
  bool _isRefreshing = false;
  bool _hasError = false;

  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isRefreshing => _isRefreshing;
  bool get hasError => _hasError;

  BudgetProvider() {
    _initAuthListener();
  }

  void _initAuthListener() {
    _authSubscription?.cancel();
    _authSubscription = _auth.authStateChanges().listen((firebaseUser) {
      debugPrint("[BudgetProvider] Auth state changed: user exists = ${firebaseUser != null}");
      if (firebaseUser == null) {
        _budget = 0;
        _isLoading = false;
        _isInitialized = false;
        _isRefreshing = false;
        _hasError = false;
        notifyListeners();
      } else {
        loadBudget();
      }
    });
  }

  // LOAD BUDGET FROM FIRESTORE
  Future<void> loadBudget({bool forceRefresh = false}) async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) {
      _budget = 0;
      _isLoading = false;
      _isInitialized = false;
      _isRefreshing = false;
      notifyListeners();
      return;
    }

    if (forceRefresh) {
      _isRefreshing = true;
    } else if (!_isInitialized) {
      _isLoading = true;
    }
    _hasError = false;
    notifyListeners();

    try {
      final data = await _firestoreService.getUserData(firebaseUser.uid);
      if (data != null) {
        _budget = (data["monthlyBudget"] ?? 0).toDouble();
      } else {
        _budget = 0;
      }
      _isInitialized = true;
    } catch (e) {
      debugPrint("[BudgetProvider] Error loading budget: $e");
      _hasError = true;
    } finally {
      _isLoading = false;
      _isRefreshing = false;
      notifyListeners();
    }
  }

  // SET BUDGET TO FIRESTORE
  Future<void> setBudget(double value) async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) {
      throw Exception("Cannot set budget: User is not authenticated.");
    }

    try {
      await _firestoreService.updateBudget(firebaseUser.uid, value);
      _budget = value;
      notifyListeners();
    } catch (e) {
      debugPrint("[BudgetProvider] Error setting budget: $e");
      rethrow;
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}