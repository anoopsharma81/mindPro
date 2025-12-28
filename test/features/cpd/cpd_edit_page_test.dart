import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metanoia_flutter/features/cpd/presentation/cpd_edit_page.dart';

void main() {
  group('CpdEditPage Functional Tests', () {
    testWidgets('displays all CPD entry fields', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: CpdEditPage(),
          ),
        ),
      );

      expect(find.text('Title'), findsOneWidget);
      expect(find.text('Type'), findsOneWidget);
      expect(find.text('Hours'), findsOneWidget);
      expect(find.text('Date'), findsOneWidget);
      expect(find.text('Notes'), findsOneWidget);
    });

    testWidgets('allows selecting CPD type', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: CpdEditPage(),
          ),
        ),
      );

      // Type dropdown should be available
      expect(find.textContaining('Type'), findsOneWidget);
    });

    testWidgets('validates required fields', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: CpdEditPage(),
          ),
        ),
      );

      final saveButton = find.text('Save');
      await tester.tap(saveButton.first);
      await tester.pump();

      expect(find.textContaining('required'), findsWidgets);
    });

    testWidgets('validates hours is a positive number', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: CpdEditPage(),
          ),
        ),
      );

      final hoursField = find.widgetWithText(TextFormField, 'Hours');
      await tester.enterText(hoursField, '-5');
      await tester.tap(find.text('Save').first);
      await tester.pump();

      expect(find.textContaining('positive'), findsWidgets);
    });

    testWidgets('allows selecting GMC domains', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: CpdEditPage(),
          ),
        ),
      );

      expect(find.textContaining('GMC Domain'), findsWidgets);
    });

    testWidgets('supports linking to reflections', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: CpdEditPage(),
          ),
        ),
      );

      expect(find.textContaining('Link to Reflection'), findsWidgets);
    });
  });
}

