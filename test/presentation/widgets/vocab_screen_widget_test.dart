import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

import 'package:av3_dev_mobile/presentation/screens/vocab_screen.dart';
import 'package:av3_dev_mobile/presentation/providers/vocab_provider.dart';
import 'package:av3_dev_mobile/data/models/vocab.dart';
import '../../test_helpers.dart';

class _MockVocabBox extends MockBox<Vocab> {}

void main() {
  setUpAll(() {
    // register fallback for Vocab so mocktail can use `any()` with that type
    registerFallbackValue(Vocab(word: '', meaning: '', example: ''));
  });

  testWidgets('VocabScreen empty state and add dialog', (WidgetTester tester) async {
    final mockBox = _MockVocabBox();
    when(() => mockBox.values).thenReturn(<Vocab>[]);
    when(() => mockBox.add(any())).thenAnswer((_) async => 0);

    final provider = VocabProvider(mockBox);
    await pumpWidgetWithProviders(tester, const VocabScreen(), providers: [ChangeNotifierProvider<VocabProvider>.value(value: provider)]);

    expect(find.text('No vocabulary yet. Add some.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    expect(find.text('Add Vocabulary'), findsOneWidget);
  });
}
