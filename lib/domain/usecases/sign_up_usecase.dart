import '../repositories/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SignUpUseCase {
  final AuthRepository _repository;
  SignUpUseCase(this._repository);

  Future<User?> call(String email, String password) async {
    return _repository.signUp(email, password);
  }
}
