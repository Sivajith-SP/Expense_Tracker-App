import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';

class UserProvider extends ChangeNotifier {
  final _auth = FirebaseAuth.instance;
  final _firestoreService = FirestoreService();
  StreamSubscription<User?>? _authSubscription;

  AppUser? _user;
  AppUser? get user => _user;

  bool _isLoading = true;
  bool _isInitialized = false;

  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;

  UserProvider() {
    _initAuthListener();
  }

  void _initAuthListener() {
    _authSubscription?.cancel();
    _authSubscription = _auth.authStateChanges().listen((firebaseUser) {
      debugPrint("[UserProvider] Auth state changed: user exists = ${firebaseUser != null}");
      if (firebaseUser == null) {
        _user = null;
        _isLoading = false;
        _isInitialized = true;
        notifyListeners();
      } else {
        loadUser();
      }
    });
  }

  // LOAD USER DATA
  Future<void> loadUser() async {
    final firebaseUser = _auth.currentUser;

    if (firebaseUser == null) {
      _user = null;
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final data = await _firestoreService.getUserData(firebaseUser.uid);

      if (data != null) {
        _user = AppUser.fromMap(data);
      } else {
        // fallback (if firestore missing)
        _user = AppUser(
          name: firebaseUser.displayName ?? "User",
          email: firebaseUser.email ?? "",
        );
      }
    } catch (e) {
      debugPrint("[UserProvider] Error loading user: $e");
      // fallback safety
      _user = AppUser(
        name: firebaseUser.displayName ?? "User",
        email: firebaseUser.email ?? "",
      );
    }

    _isLoading = false;
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> updateName(String name) async {
    final firebaseUser = _auth.currentUser;

    if (firebaseUser == null) return;

    try {
      //  Update in Firestore via centralized service
      await _firestoreService.updateName(firebaseUser.uid, name);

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

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}