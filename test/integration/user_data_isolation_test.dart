import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:av3_dev_mobile/data/models/lesson.dart';
import 'package:av3_dev_mobile/data/models/vocab.dart';
import 'package:av3_dev_mobile/presentation/providers/auth_provider.dart';
import 'package:av3_dev_mobile/presentation/providers/lesson_provider.dart';
import 'package:av3_dev_mobile/presentation/providers/vocab_provider.dart';

void main() {
  late Directory tmpDir;

  setUp(() async {
    tmpDir = await Directory.systemTemp.createTemp('hive_test_integration');
    Hive.init(tmpDir.path);
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(LessonAdapter());
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(VocabAdapter());
    await Hive.openBox('auth_box');
    await Hive.openBox('ownership_box');
    await Hive.openBox<Lesson>('lessons_box');
    await Hive.openBox<Vocab>('vocab_box');
  });

  tearDown(() async {
    await Hive.close();
    try {
      tmpDir.deleteSync(recursive: true);
    } catch (_) {}
  });

  test('users have isolated lessons and vocab', () async {
    final auth = AuthProvider(useLocalAuth: true);

    // Providers wired to use auth.userEmail via getter
    final lessons = LessonProvider(Hive.box<Lesson>('lessons_box'));
    final vocabs = VocabProvider(Hive.box<Vocab>('vocab_box'));
    lessons.setCurrentEmailGetter(() => auth.userEmail);
    vocabs.setCurrentEmailGetter(() => auth.userEmail);

    // Sign up user A and add items
    await auth.signUp('a@example.com', 'passwordA');
    await lessons.add(Lesson(title: 'Lesson A1'));
    await vocabs.add(Vocab(word: 'hello', meaning: 'olá'));

    expect(lessons.items.length, 1, reason: 'User A should see their lesson');
    expect(vocabs.items.length, 1, reason: 'User A should see their vocab');

    // Sign out and sign up user B
    await auth.signOut();
    await auth.signUp('b@example.com', 'passwordB');

    // Providers refresh upon setter, ensure they see zero items for B
    lessons.setCurrentEmailGetter(() => auth.userEmail);
    vocabs.setCurrentEmailGetter(() => auth.userEmail);

    expect(lessons.items.length, 0, reason: 'User B should not see A lessons');
    expect(vocabs.items.length, 0, reason: 'User B should not see A vocabs');

    // Sign back in as A and ensure items reappear
    await auth.signOut();
    await auth.signIn('a@example.com', 'passwordA');
    lessons.setCurrentEmailGetter(() => auth.userEmail);
    vocabs.setCurrentEmailGetter(() => auth.userEmail);

    expect(lessons.items.length, 1, reason: 'User A should see their lesson after re-login');
    expect(vocabs.items.length, 1, reason: 'User A should see their vocab after re-login');
  });
}
