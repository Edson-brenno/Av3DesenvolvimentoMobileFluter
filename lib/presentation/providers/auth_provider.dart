import 'package:flutter/material.dart';
import '../../data/services/firebase_auth_service.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/usecases/sign_in_usecase.dart';
import '../../domain/usecases/sign_up_usecase.dart';
import '../../domain/usecases/sign_out_usecase.dart';

/// `AuthProvider` is a thin ChangeNotifier that coordinates authentication
/// usecases and exposes simple state to the UI (signed-in status and loading).
///
/// Responsibilities:
/// - Hold the authentication state used by the app.
/// - Expose `signIn`, `signUp` and `signOut` methods which call corresponding usecases.
/// - Notify listeners when authentication state changes.
class AuthProvider extends ChangeNotifier {
  late final AuthRepositoryImpl _repo;
  late final SignInUseCase _signIn;
  late final SignUpUseCase _signUp;
  late final SignOutUseCase _signOut;

  bool _isLoading = true;

  AuthProvider() {
    _repo = AuthRepositoryImpl(FirebaseAuthService());
    _signIn = SignInUseCase(_repo);
    _signUp = SignUpUseCase(_repo);
    _signOut = SignOutUseCase(_repo);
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
    await _signIn.call(email, password);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> signUp(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    await _signUp.call(email, password);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _signOut.call();
    notifyListeners();
  }
}
