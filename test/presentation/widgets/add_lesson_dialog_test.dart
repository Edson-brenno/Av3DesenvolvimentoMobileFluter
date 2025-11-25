import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
// path not needed here

import 'package:provider/provider.dart';
import 'package:av3_dev_mobile/data/models/lesson.dart';
import 'package:av3_dev_mobile/presentation/screens/lessons_screen.dart';
import 'package:av3_dev_mobile/presentation/providers/lesson_provider.dart';

void main() {
  late Directory tmpDir;
  late Box<Lesson> box;

  setUpAll(() async {
    tmpDir = await Directory.systemTemp.createTemp('hive_test_');
    Hive.init(tmpDir.path);
    Hive.registerAdapter(LessonAdapter());
    box = await Hive.openBox<Lesson>('lessons_test');
  });

  tearDownAll(() async {
    await box.clear();
    await box.close();
    await tmpDir.delete(recursive: true);
  });

  testWidgets('Add Lesson dialog updates question count when adding a question', (tester) async {
    final provider = LessonProvider(box);

    await tester.pumpWidget(MaterialApp(home: ChangeNotifierProvider.value(value: provider, child: const LessonsScreen())));
    await tester.pumpAndSettle();

    // Tap FAB to open Add Lesson dialog
    final fab = find.byType(FloatingActionButton);
    expect(fab, findsOneWidget);
    await tester.tap(fab);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Tap "Add Question" button inside the Add Lesson dialog
    final addQuestionBtn = find.text('Add Question');
    expect(addQuestionBtn, findsOneWidget);
    await tester.tap(addQuestionBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // The nested Add Question dialog should be visible; find its TextFields and enter values
    final nestedDialog = find.byType(AlertDialog).last;
    final fields = find.descendant(of: nestedDialog, matching: find.byType(TextField));
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.at(0), 'What is hello?');
    await tester.enterText(fields.at(1), 'Hello');

    // Tap the Add button in the nested dialog
    final nestedAdd = find.widgetWithText(ElevatedButton, 'Add').last;
    await tester.tap(nestedAdd);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // The Add Lesson dialog should now show Questions: 1
    expect(find.text('Questions: 1'), findsOneWidget);
  });
}
