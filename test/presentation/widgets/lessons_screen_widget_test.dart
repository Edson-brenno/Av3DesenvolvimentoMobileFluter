import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import '../../test_helpers.dart';
import 'package:hive/hive.dart';

import 'package:av3_dev_mobile/presentation/screens/lessons_screen.dart';
import 'package:av3_dev_mobile/presentation/providers/lesson_provider.dart';
import 'package:av3_dev_mobile/data/models/lesson.dart';

class _MockBox extends Mock implements Box<Lesson> {}

void main() {
  setUpAll(() {
    // Register a fallback Lesson for mocktail `any()` matcher
    registerFallbackValue(Lesson(title: '', content: '', difficulty: 1));
  });

  testWidgets('LessonsScreen shows empty state and opens add dialog', (WidgetTester tester) async {
    final mockBox = _MockBox();
    when(() => mockBox.values).thenReturn(<Lesson>[]);
    when(() => mockBox.add(any())).thenAnswer((_) async => 0);

    final provider = LessonProvider(mockBox);

    await pumpWidgetWithProviders(tester, const LessonsScreen(), providers: [ChangeNotifierProvider<LessonProvider>.value(value: provider)]);

    // Empty state message
    expect(find.text('No lessons yet. Add some.'), findsOneWidget);

    // Tap FAB and verify the Add dialog appears
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    expect(find.text('Add Lesson'), findsOneWidget);
  });
}
