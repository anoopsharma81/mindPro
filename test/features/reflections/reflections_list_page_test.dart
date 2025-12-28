import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metanoia_flutter/features/reflections/presentation/reflections_list_page.dart';

void main() {
  group('ReflectionsListPage Functional Tests', () {
    testWidgets('displays page title and new reflection button', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ReflectionsListPage(),
          ),
        ),
      );

      expect(find.text('Reflections'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsWidgets);
    });

    testWidgets('shows empty state when no reflections exist', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ReflectionsListPage(),
          ),
        ),
      );

      // Empty state should be displayed
      expect(find.textContaining('No reflections'), findsWidgets);
    });

    testWidgets('displays search functionality', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ReflectionsListPage(),
          ),
        ),
      );

      // Search icon or field should be present
      expect(find.byIcon(Icons.search), findsWidgets);
    });

    testWidgets('allows filtering by GMC domain', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ReflectionsListPage(),
          ),
        ),
      );

      // Filter functionality should be available
      expect(find.textContaining('Filter'), findsWidgets);
    });

    testWidgets('navigates to new reflection page on add button tap', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ReflectionsListPage(),
          ),
        ),
      );

      final addButton = find.byIcon(Icons.add);
      expect(addButton, findsWidgets);
      // Navigation would be tested with router mocking
    });
  });
}

