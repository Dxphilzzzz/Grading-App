import 'dart:async';
import 'package:flutter/material.dart';
import 'package:banzon_gradeapp/models/student.dart';
import 'package:banzon_gradeapp/services/firebase_service.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  Student? _currentStudent;
  bool _isLoading = false;
  String? _errorMessage;

  // Listen to Firebase Auth state so the UI reacts to external sign-outs
  // and app restarts automatically.
  late final StreamSubscription _authSubscription;

  AuthProvider() {
    _authSubscription = _firebaseService.authStateChanges.listen((user) async {
      if (user == null) {
        _currentStudent = null;
      } else if (_currentStudent == null || _currentStudent!.uid != user.uid) {
        // Reload profile when the user is already signed in (e.g. app restart).
        _currentStudent = await _firebaseService.fetchProfile(user.uid);
      }
      notifyListeners();
    });
  }

  // ── Getters ──────────────────────────────────────────────────────────────

  Student? get currentStudent => _currentStudent;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentStudent != null;

  // ── Actions ──────────────────────────────────────────────────────────────

  Future<bool> login(String email, String password) async {
    _setLoading(true);

    // Mock Offline Login
    if (email == 'offline@test.com' && password == 'offline') {
      await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
      _currentStudent = Student(
        uid: 'mock_uid_123',
        email: 'offline@test.com',
        studentId: 'offline',
        name: 'Mock Student (Offline)',
        course: 'BS Computer Science',
        year: '3rd Year',
      );
      _errorMessage = null;
      _setLoading(false);
      return true;
    }

    try {
      _currentStudent = await _firebaseService.login(email, password);
      _errorMessage = null;
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = _friendlyError(e);
      _setLoading(false);
      return false;
    }
  }

  Future<bool> signup(Student student, String password) async {
    _setLoading(true);
    try {
      _currentStudent = await _firebaseService.signup(student, password);
      _errorMessage = null;
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = _friendlyError(e);
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    await _firebaseService.logout();
    // _authSubscription listener will set _currentStudent = null and notify.
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Converts Firebase exception messages into user-friendly strings.
  String _friendlyError(Object e) {
    final raw = e.toString();
    if (raw.contains('user-not-found') || raw.contains('invalid-credential') || raw.contains('invalid-email')) {
      return 'Email or password is incorrect.';
    }
    if (raw.contains('wrong-password')) {
      return 'Incorrect password. Please try again.';
    }
    if (raw.contains('email-already-in-use')) {
      return 'Email is already registered. Please sign in.';
    }
    if (raw.contains('weak-password')) {
      return 'Password must be at least 6 characters.';
    }
    if (raw.contains('network-request-failed')) {
      return 'No internet connection. Please try again.';
    }
    // Strip the "Exception:" prefix from custom exceptions.
    return raw.replaceAll('Exception: ', '');
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }
}
