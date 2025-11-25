import 'package:flutter/material.dart';
import '../../data/services/firebase_auth_service.dart';
import '../../data/repositories/auth_repository_impl.dart';

class AuthProvider extends ChangeNotifier {
  final _repo = AuthRepositoryImpl(FirebaseAuthService());
  bool _isLoading = true;

  AuthProvider() {
    // Check current user at start
    _initialize();
  }

  bool get isSignedIn => _repo.currentUser != null;
  bool get isLoading => _isLoading;
  String? get userEmail => _repo.currentUser?.email;

  Future<void> _initialize() async {
    // small delay to allow Firebase to settle
    await Future.delayed(const Duration(milliseconds: 200));
    _isLoading = false;
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    await _repo.signIn(email, password);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> signUp(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    await _repo.signUp(email, password);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _repo.signOut();
    notifyListeners();
  }
}
