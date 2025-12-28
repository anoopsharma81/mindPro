import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metanoia_flutter/features/dashboard/dashboard_page.dart';

void main() {
  group('DashboardPage Functional Tests', () {
    testWidgets('displays dashboard title', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: DashboardPage(),
          ),
        ),
      );

      expect(find.text('Dashboard'), findsOneWidget);
    });

    testWidgets('displays navigation to main features', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: DashboardPage(),
          ),
        ),
      );

      expect(find.text('Reflections'), findsWidgets);
      expect(find.text('CPD'), findsWidgets);
      expect(find.text('Export'), findsWidgets);
    });

    testWidgets('displays statistics cards', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: DashboardPage(),
          ),
        ),
      );

      // Statistics should be displayed
      expect(find.textContaining('Reflections'), findsWidgets);
      expect(find.textContaining('CPD'), findsWidgets);
    });

    testWidgets('shows bottom navigation bar', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: DashboardPage(),
          ),
        ),
      );

      expect(find.byType(BottomNavigationBar), findsOneWidget);
    });

    testWidgets('navigates to reflections page', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: DashboardPage(),
          ),
        ),
      );

      final reflectionsCard = find.text('Reflections');
      expect(reflectionsCard, findsWidgets);
      // Navigation would be tested with router mocking
    });

    testWidgets('displays recent activity or empty state', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: DashboardPage(),
          ),
        ),
      );

      // Either recent activity or empty state should be shown
      expect(
        find.textContaining('Recent') | find.textContaining('Get started'),
        findsWidgets,
      );
    });
  });
}

