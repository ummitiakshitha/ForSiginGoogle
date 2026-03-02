import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

/// ──────────────────────────────────────────────
///  AUTH PROVIDER
/// ──────────────────────────────────────────────

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  UserModel? _userModel;
  bool _isLoading = false;
  String? _error;

  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _authService.currentUser != null;
  String? get uid => _authService.currentUser?.uid;

  /// Check if user's Firestore profile exists (for onboarding).
  Future<bool> checkUserProfile() async {
    final user = _authService.currentUser;
    if (user == null) return false;
    _userModel = await _firestoreService.getUser(user.uid);
    notifyListeners();
    return _userModel != null;
  }

  /// Sign up with email & password.
  Future<bool> signUp(String email, String password) async {
    _setLoading(true);
    try {
      await _authService.signUp(email: email, password: password);
      _error = null;
      return true;
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? e.code;
      return false;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Login with email & password.
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    try {
      await _authService.login(email: email, password: password);
      _error = null;
      return true;
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? e.code;
      return false;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Sign in with Google.
  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    try {
      await _authService.signInWithGoogle();
      _error = null;
      return true;
    } catch (e) {
      _error = e.toString();
      if (e is FirebaseAuthException) _error = e.message ?? e.code;
      debugPrint('AuthProvider: Google Sign-In failed: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Complete onboarding — create Firestore user doc.
  Future<bool> completeOnboarding({
    required String name,
    required String role,
    String? department,
    String? year,
  }) async {
    _setLoading(true);
    try {
      final uid = _authService.currentUser!.uid;
      final user = UserModel(
        uid: uid,
        name: name,
        role: role,
        department: department,
        year: year,
      );
      await _firestoreService.createUser(user);
      _userModel = user;
      _error = null;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Logout.
  Future<void> logout() async {
    await _authService.logout();
    _userModel = null;
    notifyListeners();
  }

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }
}
