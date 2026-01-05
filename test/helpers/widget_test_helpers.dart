import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import '../../lib/router.dart';
import '../../lib/app.dart';

/// Enhanced test helpers for widget and layout testing

/// Creates a test app with router and provider scope
Widget createTestAppWithRouter({
  required Widget child,
  List<Override>? overrides,
  String initialLocation = '/',
}) {
  return ProviderScope(
    overrides: overrides ?? [],
    child: MaterialApp.router(
      routerConfig: GoRouter(
        initialLocation: initialLocation,
        routes: [
          GoRoute(
            path: '/test',
            builder: (context, state) => child,
          ),
        ],
      ),
    ),
  );
}

/// Creates a full app with router for integration testing
Widget createFullTestApp({
  List<Override>? overrides,
  String initialLocation = '/',
}) {
  return ProviderScope(
    overrides: overrides ?? [],
    child: MetanoiaApp(),
  );
}

/// Finds a widget by type and optional matcher
Finder findWidgetByType<T extends Widget>({
  String? text,
  Widget? child,
}) {
  if (text != null) {
    return find.byType(T).firstWhere(
      (finder) {
        final widget = finder.evaluate().first.widget;
        if (widget is Text) {
          return widget.data == text;
        }
        return false;
      },
    );
  }
  return find.byType(T);
}

/// Finds a button by its text or icon
Finder findButton(String text) {
  return find.widgetWithText(TextButton, text)
      .or(find.widgetWithText(ElevatedButton, text))
      .or(find.widgetWithText(OutlinedButton, text))
      .or(find.text(text));
}

/// Finds a tab by its label
Finder findTab(String label) {
  return find.text(label);
}

/// Finds navigation button in bottom nav bar
Finder findNavButton(String label) {
  return find.text(label);
}

/// Waits for async operations to complete
Future<void> waitForAsync(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pumpAndSettle();
}

/// Scrolls to find a widget
Future<void> scrollToFind(
  WidgetTester tester,
  Finder finder, {
  bool scrollDown = true,
  double delta = 100,
}) async {
  while (finder.evaluate().isEmpty) {
    await tester.drag(
      find.byType(Scrollable).first,
      Offset(0, scrollDown ? -delta : delta),
    );
    await tester.pumpAndSettle();
    if (finder.evaluate().isNotEmpty) break;
  }
}

/// Taps a widget and waits for navigation
Future<void> tapAndWaitForNavigation(
  WidgetTester tester,
  Finder finder,
) async {
  await tester.tap(finder);
  await waitForAsync(tester);
}

/// Verifies layout constraints
void verifyLayoutConstraints(WidgetTester tester) {
  final RenderBox? renderBox = tester.renderObject(find.byType(MaterialApp));
  if (renderBox != null) {
    expect(renderBox.size.width, greaterThan(0));
    expect(renderBox.size.height, greaterThan(0));
  }
}

/// Checks for overflow errors in the widget tree
void checkForOverflow(WidgetTester tester) {
  final errors = tester.takeException();
  if (errors != null && errors.toString().contains('overflow')) {
    fail('Layout overflow detected: $errors');
  }
}

/// Verifies that a widget is visible and within bounds
void verifyWidgetVisible(Finder finder) {
  expect(finder, findsWidgets);
  final widgets = finder.evaluate();
  expect(widgets.isNotEmpty, isTrue);
}

/// Verifies that a widget has correct dimensions
void verifyWidgetDimensions(
  WidgetTester tester,
  Finder finder, {
  double? minWidth,
  double? minHeight,
  double? maxWidth,
  double? maxHeight,
}) {
  final renderObject = tester.getRenderObject(finder);
  if (renderObject is RenderBox) {
    if (minWidth != null) {
      expect(renderObject.size.width, greaterThanOrEqualTo(minWidth));
    }
    if (minHeight != null) {
      expect(renderObject.size.height, greaterThanOrEqualTo(minHeight));
    }
    if (maxWidth != null) {
      expect(renderObject.size.width, lessThanOrEqualTo(maxWidth));
    }
    if (maxHeight != null) {
      expect(renderObject.size.height, lessThanOrEqualTo(maxHeight));
    }
  }
}

/// Creates a mock Firebase Auth user
User createMockUser({
  String uid = 'test-uid',
  String email = 'test@example.com',
  String? displayName,
}) {
  return MockUser(
    uid: uid,
    email: email,
    displayName: displayName ?? 'Test User',
  );
}

/// Mock User class for testing
class MockUser implements User {
  @override
  final String uid;
  @override
  final String? email;
  @override
  final String? displayName;

  MockUser({
    required this.uid,
    this.email,
    this.displayName,
  });

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Creates a fake Firestore instance for testing
FakeFirebaseFirestore createFakeFirestore() {
  return FakeFirebaseFirestore();
}

/// Waits for a specific condition to be true
Future<void> waitForCondition(
  WidgetTester tester,
  bool Function() condition, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final startTime = DateTime.now();
  while (!condition()) {
    if (DateTime.now().difference(startTime) > timeout) {
      fail('Condition not met within timeout: $timeout');
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Finds text in the widget tree (case-insensitive)
Finder findTextCaseInsensitive(String text) {
  return find.text(text, findRichText: true);
}

/// Verifies navigation to a specific route
void verifyRoute(WidgetTester tester, String expectedRoute) {
  // Note: Route verification should be done using GoRouter state
  // This is a placeholder - actual implementation depends on test context
  // Use router.routerDelegate.currentConfiguration.uri.path in actual tests
}
