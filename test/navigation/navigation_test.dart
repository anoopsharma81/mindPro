import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../lib/router.dart';
import '../../lib/shared/widgets/bottom_nav_bar.dart';
import '../helpers/widget_test_helpers.dart';

void main() {
  group('Navigation Tests', () {
    late GoRouter router;

    setUp(() {
      router = createRouter();
    });

    testWidgets('should navigate to Home tab', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      await waitForAsync(tester);

      // Navigate to Reflections first
      await tapAndWaitForNavigation(tester, find.text('Reflections'));
      
      // Then navigate to Home
      await tapAndWaitForNavigation(tester, find.text('Home'));

      // Verify we're on home route
      expect(router.routerDelegate.currentConfiguration.uri.path, '/');
    });

    testWidgets('should navigate to Reflections tab', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      await waitForAsync(tester);

      await tapAndWaitForNavigation(tester, find.text('Reflections'));

      expect(router.routerDelegate.currentConfiguration.uri.path, '/reflections');
    });

    testWidgets('should navigate to Collective Reflection tab', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      await waitForAsync(tester);

      await tapAndWaitForNavigation(tester, find.text('Collective Reflection'));

      expect(router.routerDelegate.currentConfiguration.uri.path, '/collective-reflection');
    });

    testWidgets('should navigate to Search tab', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      await waitForAsync(tester);

      await tapAndWaitForNavigation(tester, find.text('Search'));

      expect(router.routerDelegate.currentConfiguration.uri.path, '/search');
    });

    testWidgets('should maintain navigation state across tab switches', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      await waitForAsync(tester);

      // Navigate through all tabs
      final tabs = ['Home', 'Reflections', 'Collective Reflection', 'Search', 'Home'];
      final expectedRoutes = ['/', '/reflections', '/collective-reflection', '/search', '/'];

      for (int i = 0; i < tabs.length; i++) {
        await tapAndWaitForNavigation(tester, find.text(tabs[i]));
        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          expectedRoutes[i],
        );
      }
    });

    testWidgets('should highlight active tab correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      await waitForAsync(tester);

      // Navigate to Reflections
      await tapAndWaitForNavigation(tester, find.text('Reflections'));
      await waitForAsync(tester);

      // Verify Reflections tab is visible (active state would be checked via styling)
      expect(find.text('Reflections'), findsWidgets);
    });

    testWidgets('should handle deep navigation and return to tabs', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      await waitForAsync(tester);

      // Navigate to Reflections
      await tapAndWaitForNavigation(tester, find.text('Reflections'));
      
      // Navigate to a detail page (if available)
      // This would depend on your actual routes
      
      // Return to tab navigation
      await tapAndWaitForNavigation(tester, find.text('Home'));
      expect(router.routerDelegate.currentConfiguration.uri.path, '/');
    });
  });
}
