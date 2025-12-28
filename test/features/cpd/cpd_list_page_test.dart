import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metanoia_flutter/features/cpd/presentation/cpd_list_page.dart';

void main() {
  group('CpdListPage Functional Tests', () {
    testWidgets('displays page title and add button', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: CpdListPage(),
          ),
        ),
      );

      expect(find.text('CPD'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsWidgets);
    });

    testWidgets('shows empty state when no CPD entries exist', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: CpdListPage(),
          ),
        ),
      );

      expect(find.textContaining('No CPD'), findsWidgets);
    });

    testWidgets('displays filter options by type', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: CpdListPage(),
          ),
        ),
      );

      expect(find.textContaining('Filter'), findsWidgets);
    });

    testWidgets('displays filter options by GMC domain', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: CpdListPage(),
          ),
        ),
      );

      expect(find.textContaining('Domain'), findsWidgets);
    });

    testWidgets('displays total hours summary', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: CpdListPage(),
          ),
        ),
      );

      expect(find.textContaining('Hours'), findsWidgets);
    });
  });
}

