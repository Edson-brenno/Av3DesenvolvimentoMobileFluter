import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:av3_dev_mobile/presentation/providers/auth_provider.dart';

void main() {
  group('AuthProvider local auth', () {
    late Directory tempDir;
    late Box<dynamic> box;
    late AuthProvider provider;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('hive_test_');
      Hive.init(tempDir.path);
      box = await Hive.openBox('auth_box');
      provider = AuthProvider(useLocalAuth: true);
      // Allow provider._initialize() delay to complete
      await Future.delayed(const Duration(milliseconds: 300));
    });

    tearDown(() async {
      try {
        await box.clear();
        await box.close();
      } catch (_) {}
      try {
        await tempDir.delete(recursive: true);
      } catch (_) {}
    });

    test('signUp stores user and signs in', () async {
      await provider.signUp('user@example.com', 'mypassword');
      final users = box.get('users') as Map?;
      expect(users, isNotNull);
      expect(users!['user@example.com'], isNotNull);
      expect(users['user@example.com']['salt'], isNotNull);
      expect(users['user@example.com']['hash'], isNotNull);

      final current = box.get('current_user') as Map?;
      expect(current?['email'], 'user@example.com');
      expect(provider.isSignedIn, isTrue);
      expect(provider.userEmail, 'user@example.com');
    });

    test('signOut clears session', () async {
      await provider.signUp('user2@example.com', 'pwd');
      expect(provider.isSignedIn, isTrue);
      await provider.signOut();
      expect(provider.isSignedIn, isFalse);
      expect(box.get('current_user'), isNull);
    });

    test('signIn with correct and incorrect password', () async {
      await provider.signUp('u3@example.com', 'secret');
      await provider.signOut();

      // correct password
      await provider.signIn('u3@example.com', 'secret');
      expect(provider.isSignedIn, isTrue);
      await provider.signOut();

      // incorrect password should throw
      expect(provider.signIn('u3@example.com', 'wrong'), throwsException);
    });
  });
}
