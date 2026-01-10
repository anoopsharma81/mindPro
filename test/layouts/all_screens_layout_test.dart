import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../lib/router.dart';
import '../../lib/features/dashboard/dashboard_page.dart';
import '../../lib/features/reflections/presentation/reflections_list_page.dart';
import '../../lib/features/collective_reflection/presentation/collective_reflection_page.dart';
import '../../lib/features/search/presentation/search_page.dart';
import '../../lib/shared/widgets/bottom_nav_bar.dart';
import '../helpers/widget_test_helpers.dart';

void main() {
  group('All Screens Layout Tests', () {
    testWidgets('Dashboard screen should have correct layout', (WidgetTester tester) async {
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

      verifyLayoutConstraints(tester);
      checkForOverflow(tester);
      expect(find.byType(DashboardPage), findsOneWidget);
      expect(find.byType(BottomNavBar), findsOneWidget);
    });

    testWidgets('Reflections screen should have correct layout', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: GoRouter(
              initialLocation: '/reflections',
              routes: [
                GoRoute(path: '/reflections', builder: (c, s) => const ReflectionsListPage()),
              ],
            ),
          ),
        ),
      );

      await waitForAsync(tester);

      verifyLayoutConstraints(tester);
      checkForOverflow(tester);
      expect(find.byType(ReflectionsListPage), findsOneWidget);
    });

    testWidgets('Collective Reflection screen should have correct layout', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: GoRouter(
              initialLocation: '/collective-reflection',
              routes: [
                GoRoute(
                  path: '/collective-reflection',
                  builder: (c, s) => const CollectiveReflectionPage(),
                ),
              ],
            ),
          ),
        ),
      );

      await waitForAsync(tester);

      verifyLayoutConstraints(tester);
      checkForOverflow(tester);
      expect(find.byType(CollectiveReflectionPage), findsOneWidget);
    });

    testWidgets('Search screen should have correct layout', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: GoRouter(
              initialLocation: '/search',
              routes: [
                GoRoute(path: '/search', builder: (c, s) => const SearchPage()),
              ],
            ),
          ),
        ),
      );

      await waitForAsync(tester);

      verifyLayoutConstraints(tester);
      checkForOverflow(tester);
      expect(find.byType(SearchPage), findsOneWidget);
    });

    testWidgets('all screens should handle different screen sizes', (WidgetTester tester) async {
      final screenSizes = [
        const Size(360, 640),   // Small phone
        const Size(414, 896),   // iPhone 11 Pro Max
        const Size(768, 1024),  // Tablet
        const Size(1024, 768),  // Tablet landscape
      ];

      final routes = [
        ('/', const DashboardPage()),
        ('/reflections', const ReflectionsListPage()),
        ('/collective-reflection', const CollectiveReflectionPage()),
        ('/search', const SearchPage()),
      ];

      for (final screenSize in screenSizes) {
        for (final (route, page) in routes) {
          await tester.binding.setSurfaceSize(screenSize);

          await tester.pumpWidget(
            ProviderScope(
              child: MaterialApp.router(
                routerConfig: GoRouter(
                  initialLocation: route,
                  routes: [
                    GoRoute(
                      path: route,
                      builder: (c, s) => page,
                    ),
                  ],
                ),
              ),
            ),
          );

          await waitForAsync(tester);

          verifyLayoutConstraints(tester);
          checkForOverflow(tester);
        }
      }

      await tester.binding.setSurfaceSize(null);
    });

    testWidgets('all screens should maintain layout on scroll', (WidgetTester tester) async {
      final routes = [
        ('/', const DashboardPage()),
        ('/reflections', const ReflectionsListPage()),
        ('/collective-reflection', const CollectiveReflectionPage()),
        ('/search', const SearchPage()),
      ];

      for (final (route, page) in routes) {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp.router(
              routerConfig: GoRouter(
                initialLocation: route,
                routes: [
                  GoRoute(
                    path: route,
                    builder: (c, s) => page,
                  ),
                ],
              ),
            ),
          ),
        );

        await waitForAsync(tester);

        // Try to scroll if scrollable widgets exist
        final scrollables = find.byType(Scrollable);
        if (scrollables.evaluate().isNotEmpty) {
          await tester.drag(scrollables.first, const Offset(0, -200));
          await waitForAsync(tester);

          verifyLayoutConstraints(tester);
          checkForOverflow(tester);
        }
      }
    });
  });
}
