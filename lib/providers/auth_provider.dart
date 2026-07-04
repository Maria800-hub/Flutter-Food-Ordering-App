import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';
import '../services/encryption_service.dart';
import '../services/fcm_service.dart'; // ⬅️ ADD THIS IMPORT

enum AuthStatus { unknown, authenticated, unauthenticated, guest }

class AuthProvider extends ChangeNotifier {
  AuthStatus _status = AuthStatus.unknown;
  UserModel? _user;
  String? _error;
  bool _loading = false;
  bool _rememberMe = false;

  String _role = "user";

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get error => _error;
  bool get loading => _loading;
  bool get rememberMe => _rememberMe;
  bool get isGuest => _status == AuthStatus.guest;
  bool get isLoggedIn => _status == AuthStatus.authenticated;
  String get displayName => _user?.fullName ?? 'Guest';
  String get userEmail => _user?.email ?? '';
  String get role => _role;
  bool get isAdmin => _role == "admin";

  AuthProvider() {
    _init();
  }

  Future<void> _init() async {
    FirebaseService.authStateChanges.listen((User? firebaseUser) async {
      if (firebaseUser != null) {
        final user = await FirebaseService.getUser(firebaseUser.uid);
        _user = user;
        _status = AuthStatus.authenticated;
        _role = await FirebaseService.getUserRole(firebaseUser.uid);

        // 🔥 REFRESH FCM TOKEN ON AUTH STATE CHANGE
        await FcmService.refreshToken();

        notifyListeners();
      } else {
        _user = null;
        _status = AuthStatus.unauthenticated;
        _role = "user";
        notifyListeners();
      }
    });
  }

  // ── SIGN UP ─────────────────────────────────────────────
  Future<bool> signUp({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  }) async {
    _setLoading(true);
    try {
      _user = await FirebaseService.signUp(
        fullName: fullName,
        email: email,
        password: password,
        phone: phone,
      );

      _status = AuthStatus.authenticated;
      _role = "user";
      _error = null;

      if (_rememberMe) {
        await EncryptionService.saveCredentials(email, password);
      }

      // 🔥 SAVE FCM TOKEN AFTER SIGNUP
      await FcmService.refreshToken();

      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _authError(e.code);
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── LOGIN ───────────────────────────────────────────────
  Future<bool> login(String email, String password,
      {bool rememberMe = false}) async {
    _setLoading(true);
    _rememberMe = rememberMe;

    try {
      _user = await FirebaseService.login(email, password);
      _status = AuthStatus.authenticated;
      _error = null;

      _role = await FirebaseService.getUserRole(_user!.uid);

      if (rememberMe) {
        await EncryptionService.saveCredentials(email, password);
      }

      // 🔥 SAVE FCM TOKEN AFTER LOGIN
      await FcmService.refreshToken();

      final token = await FirebaseService.currentUser?.getIdToken() ?? '';
      await EncryptionService.saveAuthToken(token, _user!.uid);

      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _authError(e.code);
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── GUEST ───────────────────────────────────────────────
  void loginAsGuest() {
    _user = UserModel.guest();
    _status = AuthStatus.guest;
    _role = "user";
    _error = null;
    notifyListeners();
  }

  // ── LOGOUT ──────────────────────────────────────────────
  Future<void> logout() async {
    _setLoading(true);

    // 🔥 CLEAR FCM TOKEN BEFORE LOGOUT
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({
          'fcmToken': null,
          'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
        });
        debugPrint('✅ FCM token cleared for user: ${user.uid}');
      } catch (e) {
        debugPrint('❌ Failed to clear FCM token: $e');
      }
    }

    await FirebaseService.logout();
    await EncryptionService.clearAuthToken();

    if (!_rememberMe) {
      await EncryptionService.clearCredentials();
    }

    _user = null;
    _status = AuthStatus.unauthenticated;
    _role = "user";

    _setLoading(false);
  }

  // ── RESET PASSWORD ──────────────────────────────────────
  Future<bool> resetPassword(String email) async {
    _setLoading(true);
    try {
      await FirebaseService.resetPassword(email);
      _error = null;
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _authError(e.code);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── UPDATE PROFILE ──────────────────────────────────────
  Future<bool> updateProfile(Map<String, dynamic> data) async {
    if (_user == null) return false;

    _setLoading(true);
    try {
      await FirebaseService.updateUser(_user!.uid, data);
      _user = await FirebaseService.getUser(_user!.uid);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── FAVORITES ───────────────────────────────────────────
  Future<void> toggleFavorite(String foodId) async {
    if (_user == null || isGuest) return;

    await FirebaseService.toggleFavorite(_user!.uid, foodId);
    _user = await FirebaseService.getUser(_user!.uid);
    notifyListeners();
  }

  bool isFavorite(String foodId) =>
      _user?.favoriteIds.contains(foodId) ?? false;

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }

  // ── REFRESH FCM TOKEN (MANUAL) ─────────────────────────
  Future<void> refreshFcmToken() async {
    await FcmService.refreshToken();
  }

  // ── ERROR HANDLING ──────────────────────────────────────
  String _authError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'network-request-failed':
        return 'Network error. Check your connection.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
