import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import '../../test_helpers.dart';

import 'package:av3_dev_mobile/presentation/screens/login_screen.dart';
import 'package:av3_dev_mobile/presentation/providers/auth_provider.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:av3_dev_mobile/domain/usecases/sign_in_usecase.dart';
import 'package:av3_dev_mobile/domain/usecases/sign_up_usecase.dart';
import 'package:av3_dev_mobile/domain/usecases/sign_out_usecase.dart';
import 'package:av3_dev_mobile/domain/repositories/auth_repository.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<void> signOut() async {}

  @override
  Future<fb.User?> signIn(String email, String password) async => null;

  @override
  Future<fb.User?> signUp(String email, String password) async => null;

  @override
  fb.User? get currentUser => null;
}

void main() {
  testWidgets('LoginScreen shows form and sign in button', (WidgetTester tester) async {
    final fakeRepo = _FakeAuthRepository();
    final signIn = SignInUseCase(fakeRepo);
    final signUp = SignUpUseCase(fakeRepo);
    final signOut = SignOutUseCase(fakeRepo);

    final provider = AuthProvider(signInUseCase: signIn, signUpUseCase: signUp, signOutUseCase: signOut);

    await pumpWidgetWithProviders(tester, const LoginScreen(), providers: [ChangeNotifierProvider<AuthProvider>.value(value: provider)]);

    // Verify fields and button exist
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.widgetWithText(ElevatedButton, 'Sign in'), findsOneWidget);
  });
}
