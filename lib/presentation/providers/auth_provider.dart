import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../data/services/firebase_auth_service.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/usecases/sign_in_usecase.dart';
import '../../domain/usecases/sign_up_usecase.dart';
import '../../domain/usecases/sign_out_usecase.dart';

// Minimal no-op AuthRepository used only so SignIn/SignUp/SignOut
// usecases can be constructed without creating Firebase-backed
// implementations during local development or tests.
class _NoOpAuthRepository implements AuthRepository {
  @override
  Future<User?> signIn(String email, String password) async => throw UnimplementedError();

  @override
  Future<User?> signUp(String email, String password) async => throw UnimplementedError();

  @override
  User? get currentUser => null;

  @override
  Future<void> signOut() async => throw UnimplementedError();
}

/// `AuthProvider` is a thin ChangeNotifier that coordinates authentication
/// usecases and exposes simple state to the UI (signed-in status and loading).
///
/// Responsibilities:
/// - Hold the authentication state used by the app.
/// - Expose `signIn`, `signUp` and `signOut` methods which call corresponding usecases.
/// - Notify listeners when authentication state changes.
class AuthProvider extends ChangeNotifier {
  AuthRepositoryImpl? _repo;
  late final SignInUseCase _signIn;
  late final SignUpUseCase _signUp;
  late final SignOutUseCase _signOut;

  bool _isLoading = true;

  /// Allows injecting usecases for easier testing. If not provided, the
  /// default implementations are created using `AuthRepositoryImpl`.
  /// If [useLocalAuth] is true, the provider will use a Hive box (`auth_box`)
  /// to store a single user credentials entry for local sign-up/sign-in.
  AuthProvider({
    SignInUseCase? signInUseCase,
    SignUpUseCase? signUpUseCase,
    SignOutUseCase? signOutUseCase,
    bool useLocalAuth = false,
  }) {
    
    if (useLocalAuth) {
      
      _signIn = signInUseCase ?? SignInUseCase(_NoOpAuthRepository());
      _signUp = signUpUseCase ?? SignUpUseCase(_NoOpAuthRepository());
      _signOut = signOutUseCase ?? SignOutUseCase(_NoOpAuthRepository());
      _useLocal = true;
      _authBox = Hive.box('auth_box');
      

      _normalizeUsersInBox();
      final stored = _authBox?.get('current_user') as Map<dynamic, dynamic>?;
      if (stored != null) {
        _localEmail = stored['email'] as String?;
        _localSignedIn = true;
      }
    } else if (signInUseCase != null && signUpUseCase != null && signOutUseCase != null) {
      _signIn = signInUseCase;
      _signUp = signUpUseCase;
      _signOut = signOutUseCase;
    } else {
      _repo = AuthRepositoryImpl(FirebaseAuthService());
      _signIn = signInUseCase ?? SignInUseCase(_repo!);
      _signUp = signUpUseCase ?? SignUpUseCase(_repo!);
      _signOut = signOutUseCase ?? SignOutUseCase(_repo!);
    }

    _initialize();
  }

  

  bool _useLocal = false;
  Box<dynamic>? _authBox;
  bool _localSignedIn = false;
  String? _localEmail;


  void _normalizeUsersInBox() {
    try {
      final raw = _authBox?.get('users');
      final Map<String, Map<String, String>> normalized = {};
      if (raw is Map) {
        raw.forEach((k, v) {
          final key = k?.toString() ?? '';
          if (key.isEmpty) return;
          if (v is Map) {
            final inner = <String, String>{};
            v.forEach((ik, iv) {
              final innerKey = ik?.toString() ?? '';
              final innerVal = iv?.toString() ?? '';
              if (innerKey.isNotEmpty && innerVal.isNotEmpty) inner[innerKey] = innerVal;
            });
            if (inner.containsKey('salt') && inner.containsKey('hash')) {
              normalized[key] = inner;
            }
          }
        });
      }

      if (normalized.isEmpty) {
        
        _authBox?.delete('users');
      } else {
        
        _authBox?.put('users', normalized);
      }

      final current = _authBox?.get('current_user');
      if (current is Map) {
        final email = current['email']?.toString();
        if (email == null || !normalized.containsKey(email)) {
          _authBox?.delete('current_user');
        }
      }
    } catch (e, st) {
      debugPrint('auth_box normalization failed: $e\n$st');
    }
  }

  Map<String, Map<String, String>> _readUsersFromBox() {
    final raw = _authBox?.get('users');
    if (raw is Map) {
      final Map<String, Map<String, String>> out = {};
      raw.forEach((k, v) {
        final key = k?.toString() ?? '';
        if (v is Map) {
          final inner = <String, String>{};
          v.forEach((ik, iv) {
            final innerKey = ik?.toString() ?? '';
            final innerVal = iv?.toString() ?? '';
            inner[innerKey] = innerVal;
          });
          out[key] = inner;
        }
      });
      return out;
    }
    return {};
  }

  bool get isSignedIn => _useLocal ? _localSignedIn : (_repo?.currentUser != null);
  bool get isLoading => _isLoading;
  String? get userEmail => _useLocal ? _localEmail : _repo?.currentUser?.email;

  Future<void> _initialize() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _isLoading = false;
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
        if (_useLocal) {
          final users = _readUsersFromBox();
          final entry = users[email];
          if (entry == null) throw Exception('Invalid credentials');
          final salt = entry['salt']!;
          final hash = entry['hash']!;
          if (_hashPassword(salt, password) == hash) {
            _localSignedIn = true;
            _localEmail = email;
            _authBox?.put('current_user', {'email': email});
          } else {
            throw Exception('Invalid credentials');
          }
        } else {
          await _signIn.call(email, password);
        }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signUp(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
        if (_useLocal) {
          final users = _readUsersFromBox();
          final salt = _generateSalt();
          final hash = _hashPassword(salt, password);
          users[email] = {'salt': salt, 'hash': hash};
          await _authBox?.put('users', users);
          _localSignedIn = true;
          _localEmail = email;
          await _authBox?.put('current_user', {'email': email});
        } else {
          await _signUp.call(email, password);
        }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    if (_useLocal) {
      _localSignedIn = false;
      _localEmail = null;
      await _authBox?.delete('current_user');
    } else {
      await _signOut.call();
    }
    notifyListeners();
  }

  // -------------------- Local auth helpers --------------------
  String _generateSalt([int length = 16]) {
    final rand = Random.secure();
    final bytes = List<int>.generate(length, (_) => rand.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hashPassword(String salt, String password) {
    final bytes = utf8.encode(salt + password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}
