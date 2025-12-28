import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metanoia_flutter/features/reflections/presentation/reflection_edit_page.dart';

void main() {
  group('ReflectionEditPage Functional Tests', () {
    testWidgets('displays all required fields for new reflection', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ReflectionEditPage(),
          ),
        ),
      );

      // Check for What/So What/Now What framework fields
      expect(find.text('What happened?'), findsOneWidget);
      expect(find.text('So what?'), findsOneWidget);
      expect(find.text('Now what?'), findsOneWidget);
      
      // Check for title field
      expect(find.text('Title'), findsOneWidget);
    });

    testWidgets('allows entering reflection title', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ReflectionEditPage(),
          ),
        ),
      );

      final titleField = find.widgetWithText(TextFormField, 'Title');
      await tester.enterText(titleField, 'Clinical Case Reflection');
      await tester.pump();

      expect(find.text('Clinical Case Reflection'), findsOneWidget);
    });

    testWidgets('displays GMC domain selector', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ReflectionEditPage(),
          ),
        ),
      );

      expect(find.textContaining('GMC Domain'), findsWidgets);
    });

    testWidgets('shows PHI warning for detected patient information', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ReflectionEditPage(),
          ),
        ),
      );

      // Enter text with potential PHI (NHS number)
      final whatField = find.widgetWithText(TextFormField, 'What happened?');
      await tester.enterText(whatField, 'Patient NHS number 1234567890');
      await tester.pump();

      // PHI warning should appear
      expect(find.textContaining('PHI'), findsWidgets);
    });

    testWidgets('allows adding tags', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ReflectionEditPage(),
          ),
        ),
      );

      // Look for tag input field
      expect(find.textContaining('Tags'), findsWidgets);
    });

    testWidgets('displays save and cancel buttons', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ReflectionEditPage(),
          ),
        ),
      );

      expect(find.text('Save'), findsWidgets);
      expect(find.text('Cancel'), findsWidgets);
    });

    testWidgets('validates required fields before saving', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ReflectionEditPage(),
          ),
        ),
      );

      // Try to save without filling required fields
      final saveButton = find.text('Save');
      await tester.tap(saveButton.first);
      await tester.pump();

      // Validation errors should appear
      expect(find.textContaining('required'), findsWidgets);
    });
  });
}

