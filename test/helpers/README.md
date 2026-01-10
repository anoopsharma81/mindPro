# Test Helpers Documentation

This directory contains test utilities and helpers for testing the Metanoia app.

## Files

### `test_helpers.dart`
General test utilities:
- `createTestApp()` - Helper for creating widget tests with ProviderScope
- `pumpAndSettleAll()` - Helper for waiting for animations
- `TestReflectionData` - Builder for reflection test data
- `TestCpdData` - Builder for CPD test data
- `TestProfileData` - Builder for profile test data

### `firestore_test_helper.dart`
Firestore mocking utilities:
- `FirestoreTestHelper` - Helper class for setting up fake Firestore
- `ReflectionTestData` - Utilities for reflection Firestore data
- `CpdTestData` - Utilities for CPD Firestore data
- `ProfileTestData` - Utilities for profile Firestore data

## Usage

### Basic Test Setup

```dart
import 'package:flutter_test/flutter_test.dart';
import '../helpers/test_helpers.dart';
import '../helpers/firestore_test_helper.dart';

void main() {
  group('My Tests', () {
    late FakeFirebaseFirestore fakeFirestore;
    late FirestoreTestHelper helper;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
      helper = FirestoreTestHelper(
        fakeFirestore: fakeFirestore,
        testUserId: 'test-user-123',
      );
    });

    test('example test', () async {
      // Set up test data
      await helper.setupTestData(
        profile: ProfileTestData.createTestProfile(),
        reflections: {
          'reflection-1': ReflectionTestData.createTestReflection(),
        },
      );

      // Run your tests...
    });
  });
}
```

### Widget Test Setup

```dart
import 'package:flutter_test/flutter_test.dart';
import '../helpers/test_helpers.dart';

void main() {
  testWidgets('My Widget Test', (tester) async {
    await tester.pumpWidget(
      createTestApp(
        child: MyWidget(),
        overrides: [
          // Add provider overrides here
        ],
      ),
    );

    await pumpAndSettleAll(tester);
    // Run your tests...
  });
}
```

## Note on FirestoreService Testing

The current `FirestoreService` uses `FirebaseFirestore.instance` directly, which makes it difficult to inject a fake Firestore instance for testing.

To properly test repositories that use `FirestoreService`, you have two options:

### Option 1: Refactor FirestoreService (Recommended)
Make `FirestoreService` accept `FirebaseFirestore` as a constructor parameter:

```dart
class FirestoreService {
  final FirebaseFirestore _firestore;
  
  FirestoreService({FirebaseFirestore? firestore}) 
    : _firestore = firestore ?? FirebaseFirestore.instance;
}
```

Then in tests:
```dart
final fakeFirestore = FakeFirebaseFirestore();
final service = FirestoreService(firestore: fakeFirestore);
final repository = ReflectionRepository(firestoreService: service);
```

### Option 2: Test Firestore Operations Directly
Test Firestore operations directly using `FakeFirebaseFirestore` (as shown in `reflection_repository_test_with_firestore.dart`).

## Dependencies

Make sure you have these in `pubspec.yaml`:

```yaml
dev_dependencies:
  fake_cloud_firestore: ^3.0.0
  mockito: ^5.4.4
  build_runner: ^2.4.7
```

## Running Tests

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/features/reflections/reflection_repository_test_with_firestore.dart

# Run with coverage
flutter test --coverage
```






