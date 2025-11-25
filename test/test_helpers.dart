import 'package:mocktail/mocktail.dart';
import 'package:hive/hive.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_test/flutter_test.dart';

// Generic mock Box for Hive types used in tests.
class MockBox<T> extends Mock implements Box<T> {}

// Create a mocked Box instance for a given type.
MockBox<T> mockBox<T>() => MockBox<T>();

// Build a testable widget tree wrapping `child` with optional providers.
Widget wrapWithProviders({required Widget child, List<dynamic>? providers}) {
  if (providers == null || providers.isEmpty) {
    return MaterialApp(home: child);
  }
  return MaterialApp(home: MultiProvider(providers: providers.cast(), child: child));
}

// Pumps a widget wrapped with providers and waits for animations to settle.
Future<void> pumpWidgetWithProviders(WidgetTester tester, Widget child, {List<dynamic>? providers}) async {
  await tester.pumpWidget(wrapWithProviders(child: child, providers: providers));
  await tester.pumpAndSettle();
}

// Helper to register fallback values for mocktail when matching domain objects.
// Call `registerFallbackValue(...)` inside your test's `setUpAll` as needed.
