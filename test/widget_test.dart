// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:life_ai/app.dart';

void main() {
  testWidgets('dashboard opens with the main sections', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: LifeAiApp()));
    await tester.pumpAndSettle();

    expect(find.text('Genel Bakış'), findsOneWidget);
    expect(find.text('Bugünkü görevler'), findsOneWidget);
    expect(find.text('LIFE AI’a sor'), findsOneWidget);
  });

  testWidgets('assistant sends a message and shows a demo response',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: LifeAiApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AI Asistan'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Selam');
    await tester.tap(find.byKey(const ValueKey('assistant-send')));
    await tester.pumpAndSettle();

    expect(find.text('Selam'), findsNWidgets(2));
    expect(
        find.textContaining('Ben LIFE AI demo asistanıyım.'), findsOneWidget);
  });
}
