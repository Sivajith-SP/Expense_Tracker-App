import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';



class UserProvider extends ChangeNotifier {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  AppUser? _user;
  AppUser? get user => _user;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  // LOAD USER DATA
  Future<void> loadUser() async {
    final firebaseUser = _auth.currentUser;

    if (firebaseUser == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    try {
      final doc =
      await _firestore.collection("users").doc(firebaseUser.uid).get();

      if (doc.exists) {
        _user = AppUser.fromMap(doc.data()!);
      } else {
        // fallback (if firestore missing)
        _user = AppUser(
          name: firebaseUser.displayName ?? "User",
          email: firebaseUser.email ?? "",
        );
      }
    } catch (e) {
      // fallback safety
      _user = AppUser(
        name: firebaseUser.displayName ?? "User",
        email: firebaseUser.email ?? "",
      );
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateName(String name) async {
    final firebaseUser = _auth.currentUser;

    if (firebaseUser == null) return;

    try {
      //  Update in Firestore
      await _firestore.collection("users").doc(firebaseUser.uid).update({
        "name": name,
      });

      //  Update Firebase Auth display name
      await firebaseUser.updateDisplayName(name);

      //  Update local state
      _user = AppUser(
        name: name,
        email: _user?.email ?? firebaseUser.email ?? "",
      );

      notifyListeners();
    } catch (e) {
      debugPrint("Error updating name: $e");
    }
  }

  void clearUser() {
    _user = null;
    notifyListeners();
  }
}