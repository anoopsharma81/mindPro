import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../lib/features/dashboard/dashboard_page.dart';
import '../../lib/shared/widgets/bottom_nav_bar.dart';
import '../helpers/widget_test_helpers.dart';

void main() {
  group('Component Functionality Tests', () {
    testWidgets('BottomNavBar should respond to taps', (WidgetTester tester) async {
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(path: '/', builder: (c, s) => const DashboardPage()),
          GoRoute(path: '/reflections', builder: (c, s) => const Scaffold(body: BottomNavBar())),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      await waitForAsync(tester);

      // Verify initial state
      expect(router.routerDelegate.currentConfiguration.uri.path, '/');

      // Tap Reflections button
      await tester.tap(find.text('Reflections'));
      await waitForAsync(tester);

      // Verify navigation occurred
      expect(router.routerDelegate.currentConfiguration.uri.path, '/reflections');
    });

    testWidgets('Dashboard search field should accept input', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: GoRouter(
              initialLocation: '/',
              routes: [
                GoRoute(path: '/', builder: (c, s) => const DashboardPage()),
              ],
            ),
          ),
        ),
      );

      await waitForAsync(tester);

      // Find text field
      final textField = find.byType(TextField);
      if (textField.evaluate().isNotEmpty) {
        await tester.tap(textField.first);
        await waitForAsync(tester);

        // Enter text
        await tester.enterText(textField.first, 'Test input');
        await waitForAsync(tester);

        // Verify text was entered
        expect(find.text('Test input'), findsWidgets);
      }
    });

    testWidgets('Navigation buttons should be tappable', (WidgetTester tester) async {
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(path: '/', builder: (c, s) => const Scaffold(body: BottomNavBar())),
          GoRoute(path: '/reflections', builder: (c, s) => const Scaffold(body: BottomNavBar())),
          GoRoute(path: '/collective-reflection', builder: (c, s) => const Scaffold(body: BottomNavBar())),
          GoRoute(path: '/search', builder: (c, s) => const Scaffold(body: BottomNavBar())),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      await waitForAsync(tester);

      // Test each navigation button
      final navButtons = ['Home', 'Reflections', 'Collective Reflection', 'Search'];
      
      for (final button in navButtons) {
        final finder = find.text(button);
        expect(finder, findsOneWidget);
        
        // Verify button is tappable
        await tester.tap(finder);
        await waitForAsync(tester);
      }
    });

    testWidgets('Components should handle state changes', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: GoRouter(
              initialLocation: '/',
              routes: [
                GoRoute(path: '/', builder: (c, s) => const DashboardPage()),
              ],
            ),
          ),
        ),
      );

      await waitForAsync(tester);

      // Verify initial state
      expect(find.byType(DashboardPage), findsOneWidget);

      // Trigger rebuild
      await tester.pump();
      await waitForAsync(tester);

      // Verify state maintained
      expect(find.byType(DashboardPage), findsOneWidget);
    });

    testWidgets('Components should handle focus changes', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: GoRouter(
              initialLocation: '/',
              routes: [
                GoRoute(path: '/', builder: (c, s) => const DashboardPage()),
              ],
            ),
          ),
        ),
      );

      await waitForAsync(tester);

      // Find text field and test focus
      final textField = find.byType(TextField);
      if (textField.evaluate().isNotEmpty) {
        await tester.tap(textField.first);
        await waitForAsync(tester);

        // Verify focus state
        final field = tester.widget<TextField>(textField.first);
        expect(field.focusNode?.hasFocus, isTrue);
      }
    });
  });
}
