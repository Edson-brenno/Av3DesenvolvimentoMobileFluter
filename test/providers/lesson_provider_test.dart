import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import '../../lib/data/models/lesson.dart';
import '../../lib/presentation/providers/lesson_provider.dart';

void main() {
  late Directory tmpDir;

  setUp(() async {
    tmpDir = await Directory.systemTemp.createTemp('hive_test');
    Hive.init(tmpDir.path);
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(LessonAdapter());
    await Hive.openBox('auth_box');
    await Hive.openBox('ownership_box');
    await Hive.openBox<Lesson>('lessons_box');
  });

  tearDown(() async {
    await Hive.close();
    try {
      tmpDir.deleteSync(recursive: true);
    } catch (_) {}
  });

  test('user A sees only their lessons, user B sees none', () async {
    final auth = Hive.box('auth_box');
    final lessonsBox = Hive.box<Lesson>('lessons_box');
    final ownership = Hive.box('ownership_box');

    // Sign in as user A and add a lesson
    auth.put('current_user', {'email': 'a@example.com'});
    final providerA = LessonProvider(lessonsBox);
    await providerA.add(Lesson(title: 'A lesson'));

    expect(providerA.items.length, 1);

    // Now switch to user B
    auth.put('current_user', {'email': 'b@example.com'});
    final providerB = LessonProvider(lessonsBox);
    expect(providerB.items.length, 0);

    // Ownership mapping exists and points to A
    final owners = (ownership.get('lessons') as Map).cast<String, String>();
    expect(owners.values.first, 'a@example.com');
  });

  test('legacy unowned lesson migrates to current user on load', () async {
    final auth = Hive.box('auth_box');
    final lessonsBox = Hive.box<Lesson>('lessons_box');
    final ownership = Hive.box('ownership_box');

    // Add a lesson directly to the box (legacy/unowned)
    final key = await lessonsBox.add(Lesson(title: 'legacy lesson'));

    // No owners yet
    expect(ownership.get('lessons'), isNull);

    // Now sign in as user C and load provider
    auth.put('current_user', {'email': 'c@example.com'});
    final providerC = LessonProvider(lessonsBox);

    // Provider should migrate the unowned item to current user and return it
    expect(providerC.items.length, 1);
    final owners = (ownership.get('lessons') as Map).cast<String, String>();
    expect(owners[key.toString()], 'c@example.com');
  });
}
