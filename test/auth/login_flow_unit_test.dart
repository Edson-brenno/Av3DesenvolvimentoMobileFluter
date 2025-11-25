import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:av3_dev_mobile/presentation/providers/auth_provider.dart';

void main() {
  group('AuthProvider unit login flow', () {
    late Directory tmpDir;
    late Box<dynamic> box;
    late AuthProvider provider;

    setUp(() async {
      tmpDir = await Directory.systemTemp.createTemp('hive_test_');
      Hive.init(tmpDir.path);
      box = await Hive.openBox('auth_box');
      provider = AuthProvider(useLocalAuth: true);
      // allow internal initialization delay
      await Future.delayed(const Duration(milliseconds: 300));
    });

    tearDown(() async {
      try {
        await box.clear();
        await box.close();
      } catch (_) {}
      try {
        await tmpDir.delete(recursive: true);
      } catch (_) {}
    });

    test('signUp -> signOut -> signIn', () async {
      const email = 'unitflow@example.com';
      const pass = 'unitpass';
      print('Before signup: signedIn=${provider.isSignedIn}');
      await provider.signUp(email, pass);
      print('After signup: signedIn=${provider.isSignedIn} email=${provider.userEmail}');
      expect(provider.isSignedIn, isTrue);

      await provider.signOut();
      print('After signOut: signedIn=${provider.isSignedIn}');
      expect(provider.isSignedIn, isFalse);

      // sign in again
      await provider.signIn(email, pass);
      print('After signIn: signedIn=${provider.isSignedIn} email=${provider.userEmail}');
      expect(provider.isSignedIn, isTrue);
    });
  });
}
