import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metanoia_flutter/features/reflections/presentation/reflection_edit_page.dart';
import 'package:metanoia_flutter/features/cpd/presentation/cpd_edit_page.dart';

void main() {
  group('Reflection-CPD Integration Flow Tests', () {
    testWidgets('can create reflection and link to CPD', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ReflectionEditPage(),
          ),
        ),
      );

      // Fill in reflection
      final titleField = find.widgetWithText(TextFormField, 'Title');
      await tester.enterText(titleField, 'Test Reflection');

      // Check for CPD linking option
      expect(find.textContaining('Link CPD'), findsWidgets);
    });

    testWidgets('can create CPD and link to reflection', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: CpdEditPage(),
          ),
        ),
      );

      // Fill in CPD entry
      final titleField = find.widgetWithText(TextFormField, 'Title');
      await tester.enterText(titleField, 'Test CPD Course');

      // Check for reflection linking option
      expect(find.textContaining('Link to Reflection'), findsWidgets);
    });

    testWidgets('shows linked reflections in CPD entry', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: CpdEditPage(),
          ),
        ),
      );

      // Should display linked reflections section
      expect(find.textContaining('Linked'), findsWidgets);
    });

    testWidgets('shows linked CPD in reflection entry', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ReflectionEditPage(),
          ),
        ),
      );

      // Should display linked CPD section
      expect(find.textContaining('Linked CPD'), findsWidgets);
    });
  });
}

