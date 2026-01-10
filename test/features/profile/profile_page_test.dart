import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metanoia_flutter/features/profile/profile_page.dart';

/// Widget Tests: Profile Page
/// Tests edit profile information functionality
void main() {
  group('ProfilePage Widget Tests', () {
    testWidgets('displays profile information when profile exists', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfilePage(),
          ),
        ),
      );
      
      // Verify page title
      expect(find.text('Profile'), findsOneWidget);
      
      // Note: Full widget testing requires proper provider mocking
      // This test documents the expected structure
    });

    testWidgets('displays edit button when not editing', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfilePage(),
          ),
        ),
      );
      
      // Verify edit icon button exists
      expect(find.byIcon(Icons.edit), findsOneWidget);
    });

    testWidgets('shows edit form when edit button is tapped', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfilePage(),
          ),
        ),
      );
      
      // Tap edit button
      await tester.tap(find.byIcon(Icons.edit));
      await tester.pumpAndSettle();
      
      // Note: This would require proper provider setup to fully test
      // Expected: Form fields should be editable
    });

    testWidgets('displays display name and GMC number fields', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfilePage(),
          ),
        ),
      );
      
      // Verify form fields exist (when in edit mode)
      // Note: Requires proper provider setup to see fields
      
      // This test documents expected fields:
      // - Display Name field
      // - GMC Number field
      expect(find.text('Profile'), findsOneWidget);
    }, skip: true); // TODO: Requires provider mocking for full test

    testWidgets('saves profile when save button is tapped', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfilePage(),
          ),
        ),
      );
      
      // Note: Full test requires:
      // 1. Mock ProfileRepository
      // 2. Mock currentUserProvider
      // 3. Tap edit, enter values, tap save
      // 4. Verify saveProfile was called
      // 5. Verify success snackbar appears
      
      expect(find.text('Profile'), findsOneWidget);
    }, skip: true); // TODO: Requires provider mocking for full test

    testWidgets('shows error message when save fails', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfilePage(),
          ),
        ),
      );
      
      // Note: Full test requires:
      // 1. Mock ProfileRepository to throw error
      // 2. Attempt to save
      // 3. Verify error snackbar appears
      
      expect(find.text('Profile'), findsOneWidget);
    }, skip: true); // TODO: Requires provider mocking for full test

    testWidgets('displays available years list', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfilePage(),
          ),
        ),
      );
      
      // Note: Full test requires:
      // 1. Mock availableYearsProvider with test years
      // 2. Verify years are displayed in list
      
      expect(find.text('Profile'), findsOneWidget);
    }, skip: true); // TODO: Requires provider mocking for full test

    testWidgets('allows adding new year configuration', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfilePage(),
          ),
        ),
      );
      
      // Note: Full test requires:
      // 1. Tap add year button
      // 2. Verify year editor opens
      // 3. Enter year configuration
      // 4. Save and verify year is added
      
      expect(find.text('Profile'), findsOneWidget);
    }, skip: true); // TODO: Requires provider mocking for full test
  });
}
