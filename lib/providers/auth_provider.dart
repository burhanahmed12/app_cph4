import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../models/user_model/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseFirestore db = FirebaseFirestore.instance;
  final AuthService authService = AuthService();

  UserModel? user;
  bool isloading = true;

  bool get isAdmin => user?.isAdmin ?? false;

  AuthProvider() {
    checkAuth();
  }

  Future<void> checkAuth() async {
    try {
      final firebaseUser = authService.authUser;

      if (firebaseUser == null) {
        isloading = false;
        notifyListeners();
        return;
      }

      final doc =
          await db.collection('users').doc(firebaseUser.uid).get();

      if (doc.exists && doc.data() != null) {
        user = UserModel.fromMap(doc.data()!, firebaseUser.uid);
      } else {
        await authService.logout();
        user = null;
      }
    } catch (_) {
      user = null;
    }
    isloading = false;
    notifyListeners();
  }

  Future<String?> login(String email, String password) async {
    try {
      final firebaseUser = await authService.login(email, password);
      if (firebaseUser == null) return 'Invalid email or password';

      final doc =
          await db.collection('users').doc(firebaseUser.uid).get();

      if (!doc.exists || doc.data() == null) {
        await authService.logout();
        return 'No profile found for this account. Please register first.';
      }

      user = UserModel.fromMap(doc.data()!, firebaseUser.uid);
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      return _authErrorMessage(e);
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      final firebaseUser =
          await authService.register(name, email.trim(), password);
      if (firebaseUser == null) return 'Registration failed. Try again.';

      await db.collection('users').doc(firebaseUser.uid).set({
        'name': name.trim(),
        'email': email.trim(),
        'role': role,
      });

      user = UserModel(
        id: firebaseUser.uid,
        name: name.trim(),
        email: email.trim(),
        role: role,
      );
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      return _authErrorMessage(e);
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> logout() async {
    await authService.logout();
    user = null;
    notifyListeners();
  }

  String _authErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Check your connection.';
      default:
        return e.message ?? 'Something went wrong. Please try again.';
    }
  }
}
