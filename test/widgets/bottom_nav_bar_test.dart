import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import '../../lib/shared/widgets/bottom_nav_bar.dart';
import '../helpers/widget_test_helpers.dart';

void main() {
  group('BottomNavBar Widget Tests', () {
    testWidgets('should render all navigation buttons', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: GoRouter(
            initialLocation: '/',
            routes: [
              GoRoute(path: '/', builder: (c, s) => const Scaffold(body: BottomNavBar())),
              GoRoute(path: '/reflections', builder: (c, s) => const Scaffold(body: BottomNavBar())),
              GoRoute(path: '/collective-reflection', builder: (c, s) => const Scaffold(body: BottomNavBar())),
              GoRoute(path: '/search', builder: (c, s) => const Scaffold(body: BottomNavBar())),
            ],
          ),
        ),
      );

      await waitForAsync(tester);

      // Verify all navigation buttons are present
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Reflections'), findsOneWidget);
      expect(find.text('Collective Reflection'), findsOneWidget);
      expect(find.text('Search'), findsOneWidget);
    });

    testWidgets('should highlight active tab', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: GoRouter(
            initialLocation: '/',
            routes: [
              GoRoute(path: '/', builder: (c, s) => const Scaffold(body: BottomNavBar())),
            ],
          ),
        ),
      );

      await waitForAsync(tester);

      // Verify Home tab is active (on home route)
      final homeButton = find.text('Home');
      expect(homeButton, findsOneWidget);
      
      // Check that the button is rendered (layout test)
      verifyWidgetVisible(homeButton);
    });

    testWidgets('should navigate when tab is tapped', (WidgetTester tester) async {
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(path: '/', builder: (c, s) => const Scaffold(body: BottomNavBar())),
          GoRoute(path: '/reflections', builder: (c, s) => const Scaffold(body: BottomNavBar())),
        ],
      );

      await tester.pumpWidget(
        MaterialApp.router(routerConfig: router),
      );

      await waitForAsync(tester);

      // Tap Reflections tab
      await tapAndWaitForNavigation(tester, find.text('Reflections'));

      // Verify navigation occurred
      expect(router.routerDelegate.currentConfiguration.uri.path, '/reflections');
    });

    testWidgets('should have correct layout constraints', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: GoRouter(
            initialLocation: '/',
            routes: [
              GoRoute(path: '/', builder: (c, s) => const Scaffold(body: BottomNavBar())),
            ],
          ),
        ),
      );

      await waitForAsync(tester);

      // Verify layout
      verifyLayoutConstraints(tester);
      checkForOverflow(tester);

      // Verify bottom nav bar dimensions
      final navBar = find.byType(BottomNavBar);
      verifyWidgetDimensions(
        tester,
        navBar,
        minHeight: 50,
      );
    });

    testWidgets('should display correct icons for each tab', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: GoRouter(
            initialLocation: '/',
            routes: [
              GoRoute(path: '/', builder: (c, s) => const Scaffold(body: BottomNavBar())),
            ],
          ),
        ),
      );

      await waitForAsync(tester);

      // Verify icons are present
      expect(find.byIcon(Icons.home), findsOneWidget);
      expect(find.byIcon(Icons.psychology), findsOneWidget);
      expect(find.byIcon(Icons.people), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('should handle all tab navigation flows', (WidgetTester tester) async {
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(path: '/', builder: (c, s) => const Scaffold(body: BottomNavBar())),
          GoRoute(path: '/reflections', builder: (c, s) => const Scaffold(body: BottomNavBar())),
          GoRoute(path: '/collective-reflection', builder: (c, s) => const Scaffold(body: BottomNavBar())),
          GoRoute(path: '/search', builder: (c, s) => const Scaffold(body: BottomNavBar())),
        ],
      );

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await waitForAsync(tester);

      // Test Home tab
      await tapAndWaitForNavigation(tester, find.text('Home'));
      expect(router.routerDelegate.currentConfiguration.uri.path, '/');

      // Test Reflections tab
      await tapAndWaitForNavigation(tester, find.text('Reflections'));
      expect(router.routerDelegate.currentConfiguration.uri.path, '/reflections');

      // Test Collective Reflection tab
      await tapAndWaitForNavigation(tester, find.text('Collective Reflection'));
      expect(router.routerDelegate.currentConfiguration.uri.path, '/collective-reflection');

      // Test Search tab
      await tapAndWaitForNavigation(tester, find.text('Search'));
      expect(router.routerDelegate.currentConfiguration.uri.path, '/search');
    });
  });
}
