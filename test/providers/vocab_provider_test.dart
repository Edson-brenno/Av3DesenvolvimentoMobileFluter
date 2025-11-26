import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import '../../lib/data/models/vocab.dart';
import '../../lib/presentation/providers/vocab_provider.dart';

void main() {
  late Directory tmpDir;

  setUp(() async {
    tmpDir = await Directory.systemTemp.createTemp('hive_test');
    Hive.init(tmpDir.path);
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(VocabAdapter());
    await Hive.openBox('auth_box');
    await Hive.openBox('ownership_box');
    await Hive.openBox<Vocab>('vocab_box');
  });

  tearDown(() async {
    await Hive.close();
    try {
      tmpDir.deleteSync(recursive: true);
    } catch (_) {}
  });

  test('user A sees only their vocab entries, user B sees none', () async {
    final auth = Hive.box('auth_box');
    final vocabBox = Hive.box<Vocab>('vocab_box');
    final ownership = Hive.box('ownership_box');

    // Sign in as user A and add a vocab
    auth.put('current_user', {'email': 'a@example.com'});
    final providerA = VocabProvider(vocabBox);
    await providerA.add(Vocab(word: 'hello', meaning: 'olá'));

    expect(providerA.items.length, 1);

    // Now switch to user B
    auth.put('current_user', {'email': 'b@example.com'});
    final providerB = VocabProvider(vocabBox);
    expect(providerB.items.length, 0);

    // Ownership mapping exists and points to A
    final owners = (ownership.get('vocab') as Map).cast<String, String>();
    expect(owners.values.first, 'a@example.com');
  });

  test('legacy unowned vocab migrates to current user on load', () async {
    final auth = Hive.box('auth_box');
    final vocabBox = Hive.box<Vocab>('vocab_box');
    final ownership = Hive.box('ownership_box');

    // Add a vocab directly to the box (legacy/unowned)
    final key = await vocabBox.add(Vocab(word: 'legacy', meaning: 'legado'));

    // No owners yet
    expect(ownership.get('vocab'), isNull);

    // Now sign in as user C and load provider
    auth.put('current_user', {'email': 'c@example.com'});
    final providerC = VocabProvider(vocabBox);

    // Provider should migrate the unowned item to current user and return it
    expect(providerC.items.length, 1);
    final owners = (ownership.get('vocab') as Map).cast<String, String>();
    expect(owners[key.toString()], 'c@example.com');
  });
}
