import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metanoia_flutter/features/reflections/presentation/reflection_edit_page.dart';
import 'package:metanoia_flutter/common/utils/phi_detector.dart';

void main() {
  group('PHI Detection Integration Tests', () {
    testWidgets('detects NHS number and shows warning', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ReflectionEditPage(),
          ),
        ),
      );

      final whatField = find.widgetWithText(TextFormField, 'What happened?');
      await tester.enterText(whatField, 'Patient NHS number 1234567890');
      await tester.pump();

      // PHI warning should appear
      expect(find.textContaining('PHI'), findsWidgets);
      expect(find.textContaining('NHS'), findsWidgets);
    });

    testWidgets('detects patient name and shows warning', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ReflectionEditPage(),
          ),
        ),
      );

      final whatField = find.widgetWithText(TextFormField, 'What happened?');
      await tester.enterText(whatField, 'Mr John Smith presented with symptoms');
      await tester.pump();

      expect(find.textContaining('PHI'), findsWidgets);
      expect(find.textContaining('patient name'), findsWidgets);
    });

    testWidgets('detects date of birth and shows warning', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ReflectionEditPage(),
          ),
        ),
      );

      final whatField = find.widgetWithText(TextFormField, 'What happened?');
      await tester.enterText(whatField, 'Patient DOB: 15/03/1980');
      await tester.pump();

      expect(find.textContaining('PHI'), findsWidgets);
      expect(find.textContaining('date of birth'), findsWidgets);
    });

    testWidgets('allows user to proceed despite warning', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ReflectionEditPage(),
          ),
        ),
      );

      final whatField = find.widgetWithText(TextFormField, 'What happened?');
      await tester.enterText(whatField, 'Patient NHS number 1234567890');
      await tester.pump();

      // Should have option to proceed
      expect(find.textContaining('Continue'), findsWidgets);
    });

    test('PHI detector correctly identifies multiple PHI types', () {
      const textWithMultiplePhi = '''
      Patient: Mr John Smith
      NHS Number: 1234567890
      DOB: 15/03/1980
      Address: 123 High Street, London SW1A 1AA
      Phone: 07123456789
      Email: patient@example.com
      ''';

      expect(PhiDetector.containsPhi(textWithMultiplePhi), isTrue);
      final detected = PhiDetector.detectPhi(textWithMultiplePhi);
      expect(detected, contains('NHS Number'));
      expect(detected, contains('patient name'));
      expect(detected, contains('date of birth'));
    });

    test('PHI detector allows safe generic descriptions', () {
      const safeText = '''
      A patient in their 60s presented with chest pain.
      The case highlighted the importance of thorough assessment.
      I will ensure comprehensive evaluation in future cases.
      ''';

      expect(PhiDetector.containsPhi(safeText), isFalse);
    });
  });
}

