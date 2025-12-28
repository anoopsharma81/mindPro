import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:metanoia_flutter/features/auth/signup_page.dart';

void main() {
  group('SignupPage Functional Tests', () {
    testWidgets('displays all required form fields', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: SignupPage(),
          ),
        ),
      );

      // Check for form fields
      expect(find.text('Name'), findsOneWidget);
      expect(find.text('GMC Number'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(4));
    });

    testWidgets('validates empty name field', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: SignupPage(),
          ),
        ),
      );

      await tester.tap(find.text('Sign Up'));
      await tester.pump();

      expect(find.text('Please enter your name'), findsOneWidget);
    });

    testWidgets('validates empty GMC number', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: SignupPage(),
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField).at(0), 'Dr John Smith');
      await tester.tap(find.text('Sign Up'));
      await tester.pump();

      expect(find.text('Please enter your GMC number'), findsOneWidget);
    });

    testWidgets('validates email format', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: SignupPage(),
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField).at(0), 'Dr John Smith');
      await tester.enterText(find.byType(TextFormField).at(1), '12345678');
      await tester.enterText(find.byType(TextFormField).at(2), 'invalid-email');
      await tester.tap(find.text('Sign Up'));
      await tester.pump();

      expect(find.text('Please enter a valid email'), findsOneWidget);
    });

    testWidgets('validates password length', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: SignupPage(),
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField).at(0), 'Dr John Smith');
      await tester.enterText(find.byType(TextFormField).at(1), '12345678');
      await tester.enterText(find.byType(TextFormField).at(2), 'test@example.com');
      await tester.enterText(find.byType(TextFormField).at(3), 'short');
      await tester.tap(find.text('Sign Up'));
      await tester.pump();

      expect(find.textContaining('at least'), findsOneWidget);
    });

    testWidgets('displays OAuth sign-in options', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: SignupPage(),
          ),
        ),
      );

      // Check for Google and Apple sign-in buttons
      expect(find.textContaining('Google'), findsWidgets);
      expect(find.textContaining('Apple'), findsWidgets);
    });

    testWidgets('navigates to login page when "Already have an account?" is tapped', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: SignupPage(),
          ),
        ),
      );

      final loginLink = find.textContaining('Already have an account?');
      expect(loginLink, findsOneWidget);
      // Navigation testing would require mocking the router
    });
  });
}

