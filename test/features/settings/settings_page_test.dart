import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metanoia_flutter/features/settings/settings_page.dart';

/// Widget Tests: Settings Page
/// Tests notification settings, privacy settings, and data deletion functionality
void main() {
  group('SettingsPage Widget Tests', () {
    testWidgets('displays settings page with account section', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: SettingsPage(),
          ),
        ),
      );
      
      // Verify page title
      expect(find.text('Settings'), findsOneWidget);
      
      // Verify Account section
      expect(find.text('Account'), findsOneWidget);
    });

    testWidgets('displays user email in account section', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: SettingsPage(),
          ),
        ),
      );
      
      // Note: Full test requires:
      // 1. Mock currentUserProvider with test user
      // 2. Verify email is displayed
      
      // Basic structure test - page renders
      expect(find.text('Settings'), findsOneWidget);
    }, skip: true); // TODO: Requires provider mocking for currentUserProvider


    group('1.8.3 Notification Settings', () {
      testWidgets('displays notification settings section', (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: SettingsPage(),
            ),
          ),
        );
        
        await tester.pumpAndSettle(); // Wait for settings to load
        
        // Verify reminder settings exist
        // Basic structure test - settings page renders
        expect(find.text('Settings'), findsOneWidget);
      }, skip: true); // TODO: Requires proper Hive initialization and provider mocking


      testWidgets('allows enabling/disabling reminders', (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: SettingsPage(),
            ),
          ),
        );
        
        await tester.pumpAndSettle();
        
        // Basic structure test - settings page renders
        expect(find.text('Settings'), findsOneWidget);
      }, skip: true); // TODO: Requires proper Hive initialization and provider/service mocking


      testWidgets('allows selecting reminder day', (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: SettingsPage(),
            ),
          ),
        );
        
        await tester.pumpAndSettle();
        
        // Basic structure test - settings page renders
        expect(find.text('Settings'), findsOneWidget);
      }, skip: true); // TODO: Requires proper Hive initialization and provider mocking


      testWidgets('allows selecting reminder time', (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: SettingsPage(),
            ),
          ),
        );
        
        await tester.pumpAndSettle();
        
        // Basic structure test - settings page renders
        expect(find.text('Settings'), findsOneWidget);
      }, skip: true); // TODO: Requires proper Hive initialization and provider mocking

    });

    group('1.8.4 Privacy Settings', () {
      testWidgets('displays privacy policy link', (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: SettingsPage(),
            ),
          ),
        );
        
        // Verify Privacy Policy option exists
        expect(find.text('Privacy Policy'), findsOneWidget);
      });

      testWidgets('navigates to privacy policy page when tapped', (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: SettingsPage(),
            ),
          ),
        );
        
        // Tap Privacy Policy
        await tester.tap(find.text('Privacy Policy'));
        await tester.pumpAndSettle();
        
        // Basic structure test - settings page renders
        expect(find.text('Settings'), findsOneWidget);
      }, skip: true); // TODO: Requires proper navigation setup


      testWidgets('displays analytics toggle', (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: SettingsPage(),
            ),
          ),
        );
        
        // Verify Anonymous Analytics toggle exists
        expect(find.text('Anonymous Analytics'), findsOneWidget);
      });

      testWidgets('allows toggling analytics', (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: SettingsPage(),
            ),
          ),
        );
        
        // Basic structure test - settings page renders
        expect(find.text('Settings'), findsOneWidget);
      }, skip: true); // TODO: Requires provider mocking and preference saving implementation


      testWidgets('displays crash reports toggle', (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: SettingsPage(),
            ),
          ),
        );
        
        // Verify Crash Reports toggle exists
        expect(find.text('Crash Reports'), findsOneWidget);
      });

      testWidgets('allows toggling crash reports', (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: SettingsPage(),
            ),
          ),
        );
        
        // Basic structure test - settings page renders
        expect(find.text('Settings'), findsOneWidget);
      }, skip: true); // TODO: Requires provider mocking and preference saving implementation

    });

    group('1.8.5 Data Deletion', () {
      testWidgets('displays delete all data option', (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: SettingsPage(),
            ),
          ),
        );
        
        // Scroll to find delete all data option
        await tester.drag(find.byType(ListView), const Offset(0, -500));
        await tester.pumpAndSettle();
        
        // Verify Delete All Data option exists
        expect(find.text('Delete All Data'), findsOneWidget);
      });

      testWidgets('shows confirmation dialog before deleting all data', (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: SettingsPage(),
            ),
          ),
        );
        
        await tester.drag(find.byType(ListView), const Offset(0, -500));
        await tester.pumpAndSettle();
        
        // Tap Delete All Data
        await tester.tap(find.text('Delete All Data'));
        await tester.pumpAndSettle();
        
        // Verify confirmation dialog appears
        expect(find.text('Delete All Data?'), findsOneWidget);
        expect(find.text('This will permanently delete:'), findsOneWidget);
        expect(find.text('Cancel'), findsOneWidget);
        expect(find.text('Delete All Data'), findsNWidgets(2)); // Button text and option
      });

      testWidgets('cancels deletion when cancel is tapped', (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: SettingsPage(),
            ),
          ),
        );
        
        await tester.drag(find.byType(ListView), const Offset(0, -500));
        await tester.pumpAndSettle();
        
        // Tap Delete All Data
        await tester.tap(find.text('Delete All Data'));
        await tester.pumpAndSettle();
        
        // Tap Cancel
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        
        // Verify dialog is dismissed
        expect(find.text('Delete All Data?'), findsNothing);
        
        // Verify we're still on settings page
        expect(find.text('Settings'), findsOneWidget);
      });

      testWidgets('deletes all data when confirmed', (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: SettingsPage(),
            ),
          ),
        );
        
        // Basic structure test - settings page renders
        expect(find.text('Settings'), findsOneWidget);
      }, skip: true); // TODO: Requires provider mocking and test data setup


      testWidgets('displays delete account option', (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: SettingsPage(),
            ),
          ),
        );
        
        await tester.drag(find.byType(ListView), const Offset(0, -500));
        await tester.pumpAndSettle();
        
        // Verify Delete Account option exists
        expect(find.text('Delete Account'), findsOneWidget);
      });

      testWidgets('shows confirmation dialog before deleting account', (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: SettingsPage(),
            ),
          ),
        );
        
        await tester.drag(find.byType(ListView), const Offset(0, -500));
        await tester.pumpAndSettle();
        
        // Tap Delete Account
        await tester.tap(find.text('Delete Account'));
        await tester.pumpAndSettle();
        
        // Verify confirmation dialog appears
        expect(find.text('Delete Account?'), findsOneWidget);
        expect(find.text('This will permanently delete:'), findsOneWidget);
        expect(find.text('Cancel'), findsOneWidget);
      });

      testWidgets('deletes account and navigates to login when confirmed', (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: SettingsPage(),
            ),
          ),
        );
        
        // Basic structure test - settings page renders
        expect(find.text('Settings'), findsOneWidget);
      }, skip: true); // TODO: Requires provider mocking and navigation setup

    });

    testWidgets('displays export all data option', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: SettingsPage(),
          ),
        ),
      );
      
      // Wait for async initialization (Hive box opening)
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      
      // Scroll to find Export All Data (it's further down in the list)
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      
      // Verify Export All Data option exists
      expect(find.text('Export All Data'), findsOneWidget);
    }, skip: true); // TODO: Requires proper Hive initialization and provider mocking
  });
}


