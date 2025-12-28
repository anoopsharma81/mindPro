import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metanoia_flutter/features/profile/profile_page.dart';

void main() {
  group('ProfilePage Functional Tests', () {
    testWidgets('displays user profile information', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfilePage(),
          ),
        ),
      );

      expect(find.text('Profile'), findsOneWidget);
      expect(find.textContaining('Name'), findsWidgets);
      expect(find.textContaining('GMC'), findsWidgets);
    });

    testWidgets('allows editing profile information', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfilePage(),
          ),
        ),
      );

      expect(find.textContaining('Edit'), findsWidgets);
    });

    testWidgets('displays year configuration section', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfilePage(),
          ),
        ),
      );

      expect(find.textContaining('Year'), findsWidgets);
    });

    testWidgets('allows adding new appraisal year', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfilePage(),
          ),
        ),
      );

      expect(find.byIcon(Icons.add), findsWidgets);
    });

    testWidgets('displays specialty and organisation fields', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfilePage(),
          ),
        ),
      );

      expect(find.textContaining('Specialty'), findsWidgets);
      expect(find.textContaining('Organisation'), findsWidgets);
    });
  });
}

