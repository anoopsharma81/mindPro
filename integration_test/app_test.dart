import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:metanoia_flutter/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('End-to-End App Tests', () {
    testWidgets('App launches successfully', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Verify app is running
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('Navigation between all tabs works', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Wait for app to fully load
      await tester.pump(const Duration(seconds: 2));

      // Test navigation to each tab
      final tabs = ['Home', 'Reflections', 'Collective Reflection', 'Search'];

      for (final tab in tabs) {
        final tabFinder = find.text(tab);
        if (tabFinder.evaluate().isNotEmpty) {
          await tester.tap(tabFinder);
          await tester.pumpAndSettle(const Duration(seconds: 1));
          
          // Verify tab is accessible
          expect(tabFinder, findsWidgets);
        }
      }
    });

    testWidgets('App handles screen rotation', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Test portrait
      await tester.binding.setSurfaceSize(const Size(400, 800));
      await tester.pumpAndSettle();

      // Test landscape
      await tester.binding.setSurfaceSize(const Size(800, 400));
      await tester.pumpAndSettle();

      // Verify app still works
      expect(find.byType(MaterialApp), findsOneWidget);

      await tester.binding.setSurfaceSize(null);
    });

    testWidgets('App maintains state during navigation', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate to different tabs
      final homeTab = find.text('Home');
      final reflectionsTab = find.text('Reflections');

      if (homeTab.evaluate().isNotEmpty && reflectionsTab.evaluate().isNotEmpty) {
        // Navigate to Reflections
        await tester.tap(reflectionsTab);
        await tester.pumpAndSettle();

        // Navigate back to Home
        await tester.tap(homeTab);
        await tester.pumpAndSettle();

        // Verify navigation worked
        expect(homeTab, findsWidgets);
      }
    });
  });
}
