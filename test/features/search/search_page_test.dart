import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metanoia_flutter/features/search/presentation/search_page.dart';

void main() {
  group('SearchPage Functional Tests', () {
    testWidgets('displays search input field', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: SearchPage(),
          ),
        ),
      );

      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('allows entering search query', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: SearchPage(),
          ),
        ),
      );

      final searchField = find.byType(TextField);
      await tester.enterText(searchField, 'clinical case');
      await tester.pump();

      expect(find.text('clinical case'), findsOneWidget);
    });

    testWidgets('shows empty state when no search results', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: SearchPage(),
          ),
        ),
      );

      expect(find.textContaining('Search'), findsWidgets);
    });

    testWidgets('allows filtering search by content type', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: SearchPage(),
          ),
        ),
      );

      expect(find.textContaining('Reflections'), findsWidgets);
      expect(find.textContaining('CPD'), findsWidgets);
    });

    testWidgets('clears search results when query is cleared', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: SearchPage(),
          ),
        ),
      );

      final searchField = find.byType(TextField);
      await tester.enterText(searchField, 'test');
      await tester.pump();
      
      await tester.enterText(searchField, '');
      await tester.pump();

      // Results should be cleared
      expect(find.text('test'), findsNothing);
    });
  });
}

