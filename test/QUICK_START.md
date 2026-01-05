# Test Framework Quick Start

## Quick Commands

```bash
# Install dependencies
flutter pub get

# Run all tests
flutter test

# Run specific test file
flutter test test/widgets/bottom_nav_bar_test.dart

# Run with coverage
flutter test --coverage

# Run integration tests
flutter test integration_test/app_test.dart

# Use test runner script
./test/run_all_tests.sh
```

## Test Categories

### 1. Widget Tests
Test individual components:
```bash
flutter test test/widgets/
```

### 2. Layout Tests
Test UI layouts:
```bash
flutter test test/layouts/
```

### 3. Navigation Tests
Test navigation flows:
```bash
flutter test test/navigation/
```

### 4. Functional Tests
Test component functionality:
```bash
flutter test test/functional/
```

### 5. Integration Tests
Test full app flows:
```bash
flutter test integration_test/
```

## Common Test Patterns

### Testing a Widget
```dart
testWidgets('should render correctly', (WidgetTester tester) async {
  await tester.pumpWidget(MyWidget());
  expect(find.byType(MyWidget), findsOneWidget);
});
```

### Testing Navigation
```dart
testWidgets('should navigate on tap', (WidgetTester tester) async {
  await tester.pumpWidget(createTestAppWithRouter(child: MyPage()));
  await tapAndWaitForNavigation(tester, find.text('Button'));
  // Verify navigation
});
```

### Testing Layout
```dart
testWidgets('should have correct layout', (WidgetTester tester) async {
  await tester.pumpWidget(MyWidget());
  verifyLayoutConstraints(tester);
  checkForOverflow(tester);
});
```

## Test Helpers Quick Reference

- `createTestAppWithRouter()` - Create test app with router
- `findButton()` - Find button by text
- `findTab()` - Find tab by label
- `waitForAsync()` - Wait for async operations
- `tapAndWaitForNavigation()` - Tap and wait for navigation
- `verifyLayoutConstraints()` - Verify layout
- `checkForOverflow()` - Check for overflow

## Adding a New Test

1. Create test file in appropriate directory
2. Import test helpers: `import '../helpers/widget_test_helpers.dart';`
3. Write test using patterns above
4. Run: `flutter test path/to/test.dart`

For more details, see `README_TEST_FRAMEWORK.md`
