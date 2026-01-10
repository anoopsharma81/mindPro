# Test Framework Documentation

This document describes the comprehensive test framework for the Metanoia Flutter app.

## Test Structure

```
test/
├── helpers/
│   ├── widget_test_helpers.dart      # Enhanced test utilities
│   └── test_helpers.dart              # Basic test helpers
├── widgets/
│   ├── bottom_nav_bar_test.dart       # Bottom navigation bar tests
│   └── dashboard_layout_test.dart     # Dashboard layout tests
├── layouts/
│   └── all_screens_layout_test.dart   # All screens layout tests
├── navigation/
│   └── navigation_test.dart          # Navigation and tab switching tests
├── functional/
│   └── component_functionality_test.dart  # Component functionality tests
└── integration/
    └── app_test.dart                  # End-to-end integration tests

integration_test/
└── app_test.dart                      # Full app integration tests
```

## Test Types

### 1. Widget Tests
Test individual widgets in isolation:
- Component rendering
- Widget interactions
- State management
- Props and callbacks

**Example:**
```dart
testWidgets('should render all navigation buttons', (WidgetTester tester) async {
  // Test implementation
});
```

### 2. Layout Tests
Verify UI layout and constraints:
- Screen layouts
- Responsive design
- Overflow detection
- Screen size variations
- Orientation changes

**Example:**
```dart
testWidgets('should have correct layout structure', (WidgetTester tester) async {
  verifyLayoutConstraints(tester);
  checkForOverflow(tester);
});
```

### 3. Navigation Tests
Test navigation flows:
- Tab switching
- Route navigation
- Deep linking
- Navigation state

**Example:**
```dart
testWidgets('should navigate to Reflections tab', (WidgetTester tester) async {
  await tapAndWaitForNavigation(tester, find.text('Reflections'));
  expect(router.currentConfiguration.uri.path, '/reflections');
});
```

### 4. Functional Tests
Test component functionality:
- User interactions
- Input handling
- State changes
- Focus management

**Example:**
```dart
testWidgets('search field should accept input', (WidgetTester tester) async {
  await tester.enterText(textField, 'Test input');
  expect(find.text('Test input'), findsWidgets);
});
```

### 5. Integration Tests
End-to-end app testing:
- Full app flows
- User journeys
- Cross-feature interactions

**Example:**
```dart
testWidgets('Navigation between all tabs works', (WidgetTester tester) async {
  app.main();
  await tester.pumpAndSettle();
  // Test navigation
});
```

## Test Helpers

### Widget Test Helpers (`widget_test_helpers.dart`)

#### `createTestAppWithRouter()`
Creates a test app with router configuration.

#### `createFullTestApp()`
Creates a full app instance for integration testing.

#### `findWidgetByType<T>()`
Finds widgets by type with optional text matching.

#### `findButton()`
Finds buttons by text or icon.

#### `findTab()`
Finds tabs by label.

#### `waitForAsync()`
Waits for async operations to complete.

#### `scrollToFind()`
Scrolls to find a widget.

#### `tapAndWaitForNavigation()`
Taps a widget and waits for navigation.

#### `verifyLayoutConstraints()`
Verifies layout constraints are correct.

#### `checkForOverflow()`
Checks for overflow errors in the widget tree.

#### `verifyWidgetVisible()`
Verifies that a widget is visible.

#### `verifyWidgetDimensions()`
Verifies widget dimensions.

## Running Tests

### Run all tests
```bash
flutter test
```

### Run specific test file
```bash
flutter test test/widgets/bottom_nav_bar_test.dart
```

### Run integration tests
```bash
flutter test integration_test/app_test.dart
```

### Run tests with coverage
```bash
flutter test --coverage
```

### Run tests in watch mode
```bash
flutter test --watch
```

## Test Coverage

The test framework covers:

### Components
- ✅ Bottom Navigation Bar
- ✅ Dashboard
- ✅ All main screens
- ✅ Navigation system

### Layouts
- ✅ All screen layouts
- ✅ Responsive design
- ✅ Screen size variations
- ✅ Orientation changes
- ✅ Overflow detection

### Navigation
- ✅ Tab switching
- ✅ Route navigation
- ✅ Navigation state
- ✅ Deep linking

### Functionality
- ✅ User interactions
- ✅ Input handling
- ✅ State management
- ✅ Focus management

## Best Practices

1. **Isolation**: Each test should be independent and not rely on other tests.

2. **Naming**: Use descriptive test names that explain what is being tested.

3. **Arrange-Act-Assert**: Structure tests with clear setup, action, and verification.

4. **Async Handling**: Always use `pumpAndSettle()` or `waitForAsync()` for async operations.

5. **Layout Verification**: Always check for overflow and layout constraints.

6. **Mocking**: Use mocks for external dependencies (Firebase, APIs, etc.).

7. **Coverage**: Aim for high test coverage, especially for critical paths.

## Adding New Tests

### Adding a Widget Test

1. Create a new file in `test/widgets/`:
```dart
import 'package:flutter_test/flutter_test.dart';
import '../../lib/your_widget.dart';

void main() {
  group('YourWidget Tests', () {
    testWidgets('should render correctly', (WidgetTester tester) async {
      // Test implementation
    });
  });
}
```

### Adding a Layout Test

1. Create a new file in `test/layouts/`:
```dart
import 'package:flutter_test/flutter_test.dart';
import '../helpers/widget_test_helpers.dart';

void main() {
  testWidgets('should have correct layout', (WidgetTester tester) async {
    // Setup
    await tester.pumpWidget(yourWidget);
    
    // Verify
    verifyLayoutConstraints(tester);
    checkForOverflow(tester);
  });
}
```

### Adding a Navigation Test

1. Add to `test/navigation/navigation_test.dart`:
```dart
testWidgets('should navigate to new route', (WidgetTester tester) async {
  await tapAndWaitForNavigation(tester, find.text('Button'));
  // Verify navigation
});
```

## Troubleshooting

### Tests timing out
- Increase timeout duration
- Check for infinite loops
- Verify async operations complete

### Layout overflow errors
- Check widget constraints
- Verify screen size setup
- Review flex and expanded widgets

### Navigation not working
- Verify router configuration
- Check route definitions
- Ensure proper async handling

## Continuous Integration

Tests should be run in CI/CD pipeline:
- On every pull request
- Before merging to main
- On scheduled basis

Example CI configuration:
```yaml
test:
  script:
    - flutter test
    - flutter test integration_test/app_test.dart
```
