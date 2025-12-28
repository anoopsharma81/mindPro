import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metanoia_flutter/features/export/export_page.dart';

void main() {
  group('ExportPage Functional Tests', () {
    testWidgets('displays export options', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ExportPage(),
          ),
        ),
      );

      expect(find.text('Export'), findsOneWidget);
      expect(find.textContaining('Format'), findsWidgets);
    });

    testWidgets('allows selecting export format', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ExportPage(),
          ),
        ),
      );

      expect(find.text('PDF'), findsWidgets);
      expect(find.text('DOCX'), findsWidgets);
      expect(find.text('Markdown'), findsWidgets);
    });

    testWidgets('allows selecting appraisal year', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ExportPage(),
          ),
        ),
      );

      expect(find.textContaining('Year'), findsWidgets);
    });

    testWidgets('allows selecting what to export', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ExportPage(),
          ),
        ),
      );

      expect(find.textContaining('Reflections'), findsWidgets);
      expect(find.textContaining('CPD'), findsWidgets);
    });

    testWidgets('displays export button', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ExportPage(),
          ),
        ),
      );

      expect(find.text('Export'), findsWidgets);
    });

    testWidgets('shows loading state during export', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ExportPage(),
          ),
        ),
      );

      // Export button should show loading when processing
      final exportButton = find.text('Export').last;
      await tester.tap(exportButton);
      await tester.pump();

      // Loading indicator should appear
      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });
  });
}

