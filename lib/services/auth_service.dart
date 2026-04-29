import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  // SIGN UP
  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final userCred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = userCred.user!;
      final uid = userCred.user!.uid;

      //  Set display name
      await user.updateDisplayName(name);

      //  Create user document
      await _firestore.collection("users").doc(uid).set({
        "name": name,
        "email": email,
        "createdAt": Timestamp.now(),
        "monthlyBudget": 0,
      });

      await user.reload();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // LOGIN
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      //  Reload user to ensure latest data
      await _auth.currentUser?.reload();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
  }

  //reset password
  Future<dynamic> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return true;
    } on FirebaseAuthException catch (e) {
      return e.message ?? "Something went wrong";
    }
  }

  // CURRENT USER
  User? get currentUser => _auth.currentUser;
}