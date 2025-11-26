import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/repositories/auth_repository.dart';
import '../services/firebase_auth_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthService _service;


  AuthRepositoryImpl(this._service);

  @override
  User? get currentUser => _service.currentUser;

  @override
  Future<User?> signIn(String email, String password) async {
    return _service.signInWithEmail(email, password);
  }

  @override
  Future<User?> signUp(String email, String password) async {
    return _service.signUpWithEmail(email, password);
  }

  @override
  Future<void> signOut() async {
    return _service.signOut();
  }
}
