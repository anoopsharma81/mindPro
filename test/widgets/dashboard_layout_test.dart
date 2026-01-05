import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../lib/features/dashboard/dashboard_page.dart';
import '../../lib/shared/widgets/bottom_nav_bar.dart';
import '../helpers/widget_test_helpers.dart';

void main() {
  group('Dashboard Layout Tests', () {
    testWidgets('should render dashboard with all main components', (WidgetTester tester) async {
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

      // Verify main components are present
      expect(find.byType(DashboardPage), findsOneWidget);
      expect(find.byType(BottomNavBar), findsOneWidget);
    });

    testWidgets('should have correct layout structure', (WidgetTester tester) async {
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

      // Verify layout constraints
      verifyLayoutConstraints(tester);
      checkForOverflow(tester);

      // Verify scaffold structure
      expect(find.byType(Scaffold), findsWidgets);
    });

    testWidgets('should display search input field', (WidgetTester tester) async {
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

      // Look for text field (search input)
      expect(find.byType(TextField), findsWidgets);
    });

    testWidgets('should handle responsive layout', (WidgetTester tester) async {
      // Test with different screen sizes
      await tester.binding.setSurfaceSize(const Size(400, 800));
      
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

      // Reset screen size
      await tester.binding.setSurfaceSize(null);
    });

    testWidgets('should maintain layout on orientation change', (WidgetTester tester) async {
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

      // Simulate orientation change by resizing
      await tester.binding.setSurfaceSize(const Size(800, 400));
      await tester.pumpAndSettle();

      verifyLayoutConstraints(tester);
      checkForOverflow(tester);

      await tester.binding.setSurfaceSize(null);
    });
  });
}
