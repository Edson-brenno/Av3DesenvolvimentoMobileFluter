import '../repositories/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SignInUseCase {
  final AuthRepository _repository;
  SignInUseCase(this._repository);

  Future<User?> call(String email, String password) async {
    return _repository.signIn(email, password);
  }
}
