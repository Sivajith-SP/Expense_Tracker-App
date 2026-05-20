import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../models/expense_model.dart';

class FirestoreService {
  // Singleton pattern for centralized access
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  FirestoreService._internal() {
    _logStartupDiagnostics();
    _setupAuthStateListener();
  }

  // Debug logger
  void _log(String message) {
    if (kDebugMode) {
      print("[FirestoreService] ${DateTime.now().toIso8601String()}: $message");
    }
  }

  // Startup Diagnostics
  void _logStartupDiagnostics() {
    try {
      final app = Firebase.app();
      _log("=========================================");
      _log("   FIRESTORE STARTUP DIAGNOSTICS");
      _log("=========================================");
      _log("Firebase App Name: ${app.name}");
      _log("Firebase Project ID: ${app.options.projectId}");
      _log("Firebase API Key: ${app.options.apiKey}");
      _log("Firebase App ID: ${app.options.appId}");
      _log("Google Play Services / Device Support is active.");
      _log("=========================================");
    } catch (e) {
      _log("Error during startup diagnostics: $e");
    }
  }

  // Listen to Auth State Transitions
  void _setupAuthStateListener() {
    _auth.authStateChanges().listen((user) {
      _log("=========================================");
      _log("      AUTH STATE TRANSITION DETECTED");
      _log("=========================================");
      if (user != null) {
        _log("Status: SIGNED IN");
        _log("User UID: ${user.uid}");
        _log("User Email: ${user.email}");
        _log("User Display Name: ${user.displayName}");
        
        // Trigger self connectivity & permission test shortly after login
        Future.delayed(const Duration(seconds: 1), () {
          runConnectivityTest();
        });
      } else {
        _log("Status: SIGNED OUT / NO USER");
      }
      _log("=========================================");
    });
  }

  // Safe currentUser check
  User? get _currentUser {
    final user = _auth.currentUser;
    return user;
  }

  // Generic Safe Retry logic for Firestore Reads
  Future<T> _retry<T>(Future<T> Function() operation, {int retries = 3, Duration delay = const Duration(seconds: 1)}) async {
    int attempts = 0;
    while (true) {
      try {
        return await operation();
      } catch (e) {
        attempts++;
        _log("Read attempt $attempts failed with error: $e");
        if (attempts >= retries) {
          rethrow;
        }
        await Future.delayed(delay * attempts);
      }
    }
  }

  // CONNECTIVITY & PERMISSION TEST
  Future<bool> runConnectivityTest() async {
    final user = _currentUser;
    if (user == null) {
      _log("❌ Connectivity test failed: No user is currently authenticated.");
      return false;
    }

    final uid = user.uid;
    _log("⚡ Starting Firestore Connectivity and Permission Test for UID: $uid");

    bool userDocSuccess = false;
    bool expenseDocSuccess = false;

    // Test 1: Write/Read/Delete Temp Doc in users/{uid}
    try {
      final userDocRef = _firestore.collection("users").doc(uid);
      _log("👉 Testing path [users/$uid] (Write/Read/Delete)");
      
      // We will perform a write by updating or merging a temp field
      await userDocRef.set({"temp_conn_test": "success"}, SetOptions(merge: true));
      _log("   ✅ [users/$uid] Set/Update temporary field success!");

      final snapshot = await userDocRef.get();
      if (snapshot.exists && snapshot.data()?["temp_conn_test"] == "success") {
        _log("   ✅ [users/$uid] Read back temporary field success!");
      } else {
        _log("   ❌ [users/$uid] Read back failed: Data mismatch or empty!");
      }

      // Cleanup
      await userDocRef.update({"temp_conn_test": FieldValue.delete()});
      _log("   ✅ [users/$uid] Cleanup temporary field success!");
      userDocSuccess = true;
    } on FirebaseException catch (e) {
      _log("    [users/$uid] FirebaseException: [${e.code}] ${e.message}");
      if (e.code == 'permission-denied') {
        _log("   [users/$uid] Diagnosis: Permission Denied! Your Firestore Rules reject access to users/$uid. Make sure rules match user authorization.");
      }
    } catch (e) {
      _log("    [users/$uid] General error: $e");
    }

    // Test 2: Write/Read/Delete Temp Doc in users/{uid}/expenses/{temp_expense_doc}
    try {
      final expenseDocRef = _firestore
          .collection("users")
          .doc(uid)
          .collection("expenses")
          .doc("temp_conn_test_id");
          
      _log(" Testing path [users/$uid/expenses/temp_conn_test_id] (Write/Read/Delete)");

      await expenseDocRef.set({
        "amount": 1.0,
        "categoryName": "Test",
        "note": "Connectivity Test Document",
        "date": Timestamp.now(),
        "createdAt": FieldValue.serverTimestamp(),
      });
      _log("    [users/$uid/expenses] Write temp document success!");

      final snapshot = await expenseDocRef.get();
      if (snapshot.exists && snapshot.data()?["categoryName"] == "Test") {
        _log("    [users/$uid/expenses] Read back temp document success!");
      } else {
        _log("    [users/$uid/expenses] Read back failed: Data mismatch or empty!");
      }

      await expenseDocRef.delete();
      _log("    [users/$uid/expenses] Delete temp document success!");
      expenseDocSuccess = true;
    } on FirebaseException catch (e) {
      _log("    [users/$uid/expenses] FirebaseException: [${e.code}] ${e.message}");
      if (e.code == 'permission-denied') {
        _log("   ⚠ [users/$uid/expenses] Diagnosis: Permission Denied! Your Firestore Rules reject write/read access to users/$uid/expenses. Please check nested subcollection rules.");
      }
    } catch (e) {
      _log("    [users/$uid/expenses] General error: $e");
    }

    final allSuccess = userDocSuccess && expenseDocSuccess;
    if (allSuccess) {
      _log(" CONGRATULATIONS! Firestore connection and security rules are working flawlessly!");
    } else {
      _log(" ATTENTION: Firestore rules are actively rejecting your requests. Please review your security rules deployment.");
    }

    return allSuccess;
  }

  // USER OPERATIONS
  Future<void> createUser(String uid, {required String name, required String email}) async {
    _log("Query Path: users/$uid (Create)");
    if (uid.isEmpty) {
      _log(" Error: createUser failed - UID is empty.");
      throw Exception("Authentication required to create a user profile.");
    }
    try {
      await _firestore.collection("users").doc(uid).set({
        "name": name,
        "email": email,
        "createdAt": FieldValue.serverTimestamp(),
        "monthlyBudget": 0.0,
      });
      _log(" User doc created successfully at users/$uid");
    } catch (e) {
      _log(" Error creating user doc at users/$uid: $e");
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getUserData(String uid) async {
    _log("Query Path: users/$uid (Get)");
    if (uid.isEmpty) {
      _log(" Error: getUserData failed - UID is empty.");
      return null;
    }
    
    // Ensure current authenticated user matches query UID
    final authUser = _currentUser;
    if (authUser == null) {
      _log(" Security check: getUserData blocked - user is not authenticated.");
      return null;
    }
    if (authUser.uid != uid) {
      _log(" Security check: getUserData blocked - authenticated UID (${authUser.uid}) does not match query UID ($uid).");
      return null;
    }

    try {
      return await _retry(() async {
        final doc = await _firestore.collection("users").doc(uid).get();
        return doc.data();
      });
    } on FirebaseException catch (e) {
      _log(" FirebaseException fetching user data (code: ${e.code}): ${e.message}");
      if (e.code == 'permission-denied') {
        _log(" Permission Denied on users/$uid path. Returning safe fallback.");
      }
      return null;
    } catch (e) {
      _log(" Unexpected error fetching user data: $e");
      return null;
    }
  }

  Future<void> updateBudget(String uid, double budget) async {
    _log("Query Path: users/$uid (Update Budget: $budget)");
    if (uid.isEmpty) {
      _log(" Error: updateBudget failed - UID is empty.");
      throw Exception("Authentication required to update budget.");
    }
    
    final authUser = _currentUser;
    if (authUser == null || authUser.uid != uid) {
      _log(" Security check: updateBudget blocked - unauthorized user.");
      throw Exception("Unauthorized update request.");
    }

    try {
      await _firestore.collection("users").doc(uid).update({
        "monthlyBudget": budget,
      });
      _log(" Budget updated successfully at users/$uid");
    } catch (e) {
      _log(" Error updating budget at users/$uid: $e");
      rethrow;
    }
  }

  Future<void> updateName(String uid, String name) async {
    _log("Query Path: users/$uid (Update Name: $name)");
    if (uid.isEmpty) {
      _log(" Error: updateName failed - UID is empty.");
      throw Exception("Authentication required to update profile.");
    }
    
    final authUser = _currentUser;
    if (authUser == null || authUser.uid != uid) {
      _log(" Security check: updateName blocked - unauthorized user.");
      throw Exception("Unauthorized update request.");
    }

    try {
      await _firestore.collection("users").doc(uid).update({
        "name": name,
      });
      _log(" Name updated successfully at users/$uid");
    } catch (e) {
      _log(" Error updating name at users/$uid: $e");
      rethrow;
    }
  }

  // EXPENSE OPERATIONS
  Future<void> addExpense(String uid, {
    required double amount,
    required String categoryName,
    required DateTime date,
    String? note,
  }) async {
    _log("Query Path: users/$uid/expenses (Add)");
    if (uid.isEmpty) {
      _log(" Error: addExpense failed - UID is empty.");
      throw Exception("Authentication required to add an expense.");
    }
    
    final authUser = _currentUser;
    if (authUser == null || authUser.uid != uid) {
      _log(" Security check: addExpense blocked - unauthorized user.");
      throw Exception("Unauthorized add request.");
    }

    try {
      await _firestore
          .collection("users")
          .doc(uid)
          .collection("expenses")
          .add({
        "amount": amount,
        "categoryName": categoryName,
        "note": note ?? "",
        "date": Timestamp.fromDate(date),
        "createdAt": FieldValue.serverTimestamp(),
      });
      _log(" Expense added successfully at users/$uid/expenses");
    } catch (e) {
      _log("Error adding expense: $e");
      rethrow;
    }
  }

  Future<void> deleteExpense(String uid, String expenseId) async {
    _log("Query Path: users/$uid/expenses/$expenseId (Delete)");
    if (uid.isEmpty) {
      _log(" Error: deleteExpense failed - UID is empty.");
      throw Exception("Authentication required to delete an expense.");
    }
    
    final authUser = _currentUser;
    if (authUser == null || authUser.uid != uid) {
      _log("Security check: deleteExpense blocked - unauthorized user.");
      throw Exception("Unauthorized delete request.");
    }

    try {
      await _firestore
          .collection("users")
          .doc(uid)
          .collection("expenses")
          .doc(expenseId)
          .delete();
      _log(" Expense $expenseId deleted successfully from users/$uid/expenses");
    } catch (e) {
      _log(" Error deleting expense $expenseId: $e");
      rethrow;
    }
  }

  Stream<List<ExpenseModel>> getExpensesStream(String uid) {
    _log("Query Path: users/$uid/expenses (Stream)");
    
    if (uid.isEmpty) {
      _log(" Error: getExpensesStream called with empty UID. Returning empty stream.");
      return Stream.value([]);
    }

    final authUser = _currentUser;
    if (authUser == null || authUser.uid != uid) {
      _log(" Security check: getExpensesStream blocked - unauthorized user UID (${authUser?.uid}) querying ($uid). Returning empty stream.");
      return Stream.value([]);
    }

    try {
      return _firestore
          .collection("users")
          .doc(uid)
          .collection("expenses")
          .orderBy("createdAt", descending: true)
          .snapshots()
          .map((snapshot) {
            _log(" Received snapshot from users/$uid/expenses. Doc count: ${snapshot.docs.length}");
            return snapshot.docs
                .map((doc) => ExpenseModel.fromMap(doc.data(), doc.id))
                .toList();
          })
          .handleError((error) {
            _log(" Error in expenses stream at users/$uid/expenses: $error");
            if (error is FirebaseException) {
              _log("   FirebaseException code: ${error.code}, message: ${error.message}");
              if (error.code == 'permission-denied') {
                _log("   ️ Permission denied on stream. Returning safe fallback (empty list).");
              }
            }
            return <ExpenseModel>[];
          });
    } catch (e) {
      _log(" Critical error creating expenses stream for users/$uid/expenses: $e");
      return Stream.value([]);
    }
  }
}
