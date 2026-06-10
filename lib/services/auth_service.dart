import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static bool get isLoggedIn => _auth.currentUser != null;
  static String? get currentUserEmail => _auth.currentUser?.email;
  static String? get currentUserId => _auth.currentUser?.uid;

  /// Register a new user with email and password.
  /// Returns null on success, or an error message string on failure.
  static Future<String?> register(String email, String password) async {
    try {
      debugPrint('[AuthService] Registering: ${email.trim()}');
      final result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      debugPrint('[AuthService] Register success: ${result.user?.uid}');
      return null;
    } on FirebaseAuthException catch (e) {
      debugPrint('[AuthService] Register FirebaseAuthException: code=${e.code} msg=${e.message}');
      return _friendlyError(e.code, e.message);
    } catch (e) {
      debugPrint('[AuthService] Register unexpected error: $e');
      return 'An unexpected error occurred: $e';
    }
  }

  /// Sign in with email and password.
  /// Returns null on success, or an error message string on failure.
  static Future<String?> login(String email, String password) async {
    try {
      debugPrint('[AuthService] Logging in: ${email.trim()}');
      final result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      debugPrint('[AuthService] Login success: ${result.user?.uid}');
      return null;
    } on FirebaseAuthException catch (e) {
      debugPrint('[AuthService] Login FirebaseAuthException: code=${e.code} msg=${e.message}');
      return _friendlyError(e.code, e.message);
    } catch (e) {
      debugPrint('[AuthService] Login unexpected error: $e');
      return 'An unexpected error occurred: $e';
    }
  }

  static Future<void> logout() async {
    await _auth.signOut();
  }

  static String _friendlyError(String code, String? message) {
    switch (code) {
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'Email/Password sign-in is not enabled in Firebase Console.';
      case 'configuration-not-found':
        return 'Firebase Auth is not configured. Enable Email/Password in Firebase Console → Authentication → Sign-in method.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      case 'invalid-credential':
        return 'Invalid credentials. Please check your email and password.';
      default:
        return 'Auth error [$code]: ${message ?? 'Please try again.'}';
    }
  }
}
