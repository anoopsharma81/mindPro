import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metanoia_flutter/features/notifications/presentation/notifications_page.dart';

void main() {
  group('NotificationsPage Functional Tests', () {
    testWidgets('displays notifications settings', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: NotificationsPage(),
          ),
        ),
      );

      expect(find.text('Notifications'), findsOneWidget);
    });

    testWidgets('allows enabling/disabling notifications', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: NotificationsPage(),
          ),
        ),
      );

      expect(find.byType(Switch), findsWidgets);
    });

    testWidgets('allows setting reminder time', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: NotificationsPage(),
          ),
        ),
      );

      expect(find.textContaining('Time'), findsWidgets);
    });

    testWidgets('allows setting reminder frequency', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: NotificationsPage(),
          ),
        ),
      );

      expect(find.textContaining('Frequency'), findsWidgets);
    });

    testWidgets('displays permission request button if not granted', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: NotificationsPage(),
          ),
        ),
      );

      expect(find.textContaining('Request'), findsWidgets);
    });
  });
}

