import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';

import 'package:av3_dev_mobile/presentation/providers/auth_provider.dart';
import 'package:av3_dev_mobile/presentation/screens/login_screen.dart';

void main() {
  late Directory tmpDir;
  late Box<dynamic> authBox;
  late AuthProvider authProvider;

  setUpAll(() async {
    tmpDir = await Directory.systemTemp.createTemp('hive_test_');
    Hive.init(tmpDir.path);
    authBox = await Hive.openBox('auth_box');
  });

  tearDownAll(() async {
    try {
      await authBox.clear();
      await authBox.close();
    } catch (_) {}
    try {
      await tmpDir.delete(recursive: true);
    } catch (_) {}
  });

  testWidgets('Signup then Signin flow with debug logs', (tester) async {
    authProvider = AuthProvider(useLocalAuth: true);
    // wait for provider._initialize delay
    await Future.delayed(const Duration(milliseconds: 300));

    await tester.pumpWidget(MaterialApp(home: ChangeNotifierProvider.value(value: authProvider, child: const LoginScreen())));
    await tester.pumpAndSettle();

    const testEmail = 'flow@example.com';
    const testPass = 'password123';

    // Initially not signed in
    expect(authProvider.isSignedIn, isFalse);
    print('Initial signedIn=${authProvider.isSignedIn}');

    // Attempt sign in with no account -> should show snackbar
    final emailField = find.byType(TextFormField).at(0);
    final passField = find.byType(TextFormField).at(1);
    await tester.enterText(emailField, testEmail);
    await tester.enterText(passField, testPass);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
    await tester.pumpAndSettle();
    // Snackbar should appear with failure message
    expect(find.byType(SnackBar), findsOneWidget);
    print('Observed snackbar for failed sign in');

    // Navigate to Create account
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    // Fill signup fields (signup screen has the same two TextFormField order)
    final suEmail = find.byType(TextFormField).at(0);
    final suPass = find.byType(TextFormField).at(1);
    await tester.enterText(suEmail, testEmail);
    await tester.enterText(suPass, testPass);
    // Tap Create
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create'));
    await tester.pumpAndSettle();

    // Provider should have signed in
    expect(authProvider.isSignedIn, isTrue);
    expect(authProvider.userEmail, testEmail);
    print('After signup signedIn=${authProvider.isSignedIn} email=${authProvider.userEmail}');

    // Sign out
    await authProvider.signOut();
    await tester.pumpAndSettle();
    expect(authProvider.isSignedIn, isFalse);
    print('After signOut signedIn=${authProvider.isSignedIn}');

    // Perform UI sign in
    // LoginScreen is visible again; enter creds and sign in
    await tester.enterText(emailField, testEmail);
    await tester.enterText(passField, testPass);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(authProvider.isSignedIn, isTrue);
    expect(authProvider.userEmail, testEmail);
    print('After signin signedIn=${authProvider.isSignedIn} email=${authProvider.userEmail}');
  });
}
