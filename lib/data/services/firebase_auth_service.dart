import 'package:firebase_auth/firebase_auth.dart';

/// Thin wrapper around `FirebaseAuth` to keep Firebase usage centralized
/// and easy to mock in tests. This class exposes only the methods the app
/// needs (sign-up, sign-in, sign-out, and current user access).
class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Returns the currently signed in [User] or `null` if none.
  User? get currentUser => _auth.currentUser;

  /// Create a new user with email and password.
  Future<User?> signUpWithEmail(String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    return cred.user;
  }

  /// Sign in an existing user using email/password.
  Future<User?> signInWithEmail(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
    return cred.user;
  }

  /// Sign out the current user.
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
