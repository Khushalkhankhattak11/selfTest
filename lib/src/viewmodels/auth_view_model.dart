import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._authService);

  final AuthService _authService;

  bool _isLoading = false;
  bool _showSignup = false;
  bool _acceptedTerms = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get showSignup => _showSignup;
  bool get acceptedTerms => _acceptedTerms;
  bool get obscurePassword => _obscurePassword;
  String? get errorMessage => _errorMessage;

  Stream<User?> get authStateChanges => _authService.authStateChanges;
  User? get currentUser => _authService.currentUser;

  Future<void> ensureCurrentUserDocument() {
    return _authService.ensureCurrentUserDocument();
  }

  void showLoginForm() {
    _showSignup = false;
    _errorMessage = null;
    notifyListeners();
  }

  void showSignupForm() {
    _showSignup = true;
    _errorMessage = null;
    notifyListeners();
  }

  void setAcceptedTerms(bool? value) {
    _acceptedTerms = value ?? false;
    notifyListeners();
  }

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    return _runAuthAction(
      () => _authService.signIn(email: email, password: password),
    );
  }

  Future<bool> signUp(String name, String email, String password) async {
    if (!_acceptedTerms) {
      _errorMessage = 'Please accept the Terms and Privacy Policy.';
      notifyListeners();
      return false;
    }
    return _runAuthAction(
      () => _authService.signUp(name: name, email: email, password: password),
    );
  }

  Future<void> signOut() => _authService.signOut();

  Future<bool> _runAuthAction(Future<void> Function() action) async {
    _setLoading(true);
    try {
      await action();
      _errorMessage = null;
      return true;
    } on FirebaseAuthException catch (error) {
      _errorMessage = _messageFor(error);
      return false;
    } on FirebaseException catch (error) {
      _errorMessage =
          '${error.plugin} error: ${error.message ?? error.code}.';
      return false;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _messageFor(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email or password is incorrect.';
      case 'email-already-in-use':
        return 'This email already has an account. Please log in.';
      case 'weak-password':
        return 'Password should be at least 6 characters.';
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      default:
        return error.message ?? 'Authentication failed. Please try again.';
    }
  }
}
