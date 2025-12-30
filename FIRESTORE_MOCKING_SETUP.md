# Firestore Mocking Setup Complete ✅

**Date**: December 22, 2024  
**Status**: Setup Complete

---

## What Was Added

### 1. Dependencies ✅
Added to `pubspec.yaml`:
```yaml
dev_dependencies:
  mockito: ^5.4.4
  build_runner: ^2.4.7
  fake_cloud_firestore: ^3.0.0
```

### 2. Test Helper Files ✅

#### `test/helpers/firestore_test_helper.dart`
Complete Firestore mocking infrastructure:
- `FirestoreTestHelper` - Main helper class for setting up fake Firestore
- `ReflectionTestData` - Utilities for reflection Firestore data
- `CpdTestData` - Utilities for CPD Firestore data  
- `ProfileTestData` - Utilities for profile Firestore data

#### `test/features/reflections/reflection_repository_test_with_firestore.dart`
Example test file showing how to use fake Firestore:
- Creating reflections in fake Firestore
- Listing multiple reflections
- Updating reflections
- Deleting reflections
- Querying with filters

#### `test/helpers/README.md`
Complete documentation for using test helpers

---

## Usage Example

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:metanoia_flutter/test/helpers/firestore_test_helper.dart' as test_helper;

void main() {
  group('My Repository Tests', () {
    late FakeFirebaseFirestore fakeFirestore;
    late test_helper.FirestoreTestHelper helper;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
      helper = test_helper.FirestoreTestHelper(
        fakeFirestore: fakeFirestore,
        testUserId: 'test-user-123',
      );
    });

    test('create and retrieve reflection', () async {
      // Set up test data
      final reflectionData = test_helper.ReflectionTestData.createTestReflection(
        title: 'Test Reflection',
        what: 'What happened',
        soWhat: 'Why it mattered',
        nowWhat: 'What will change',
      );

      // Add to fake Firestore
      await fakeFirestore
          .collection('profiles')
          .doc('test-user-123')
          .collection('years')
          .doc('2024')
          .collection('reflections')
          .doc('reflection-1')
          .set(reflectionData);

      // Retrieve from fake Firestore
      final doc = await fakeFirestore
          .collection('profiles')
          .doc('test-user-123')
          .collection('years')
          .doc('2024')
          .collection('reflections')
          .doc('reflection-1')
          .get();

      expect(doc.exists, isTrue);
      expect(doc.data()!['title'], 'Test Reflection');
    });
  });
}
```

---

## Important Note: FirestoreService Refactoring

**Current Limitation**: The `FirestoreService` class uses `FirebaseFirestore.instance` directly, which makes it difficult to inject a fake Firestore for testing repositories.

### Recommended Refactoring

To properly test repositories, refactor `FirestoreService` to accept Firestore as a parameter:

```dart
// Current (hard to test):
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
}

// Recommended (testable):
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

### Current Workaround

Until refactoring is done, you can:
1. Test Firestore operations directly (as shown in example tests)
2. Use the helper classes to set up test data
3. Test model serialization/deserialization independently

---

## Available Test Data Builders

### ReflectionTestData
```dart
// Create test reflection data
final data = ReflectionTestData.createTestReflection(
  title: 'My Reflection',
  what: 'What happened',
  domains: [1, 2],
);

// Convert Reflection model to Firestore format
final firestoreData = ReflectionTestData.toFirestore(reflection);
```

### CpdTestData
```dart
final data = CpdTestData.createTestCpd(
  type: 'course',
  title: 'Test Course',
  hours: 5.0,
  date: DateTime.now(),
);
```

### ProfileTestData
```dart
final data = ProfileTestData.createTestProfile(
  displayName: 'Test User',
  gmcNumber: '12345678',
  defaultYear: '2024',
);
```

---

## Next Steps

1. ✅ Firestore mocking infrastructure complete
2. ⚠️ **TODO**: Refactor `FirestoreService` to accept Firestore instance (optional but recommended)
3. ⚠️ **TODO**: Update repository tests to use fake Firestore
4. ⚠️ **TODO**: Create CPD repository tests with fake Firestore
5. ⚠️ **TODO**: Create Profile repository tests with fake Firestore

---

## Files Created/Modified

- ✅ `pubspec.yaml` - Added test dependencies
- ✅ `test/helpers/firestore_test_helper.dart` - Firestore mocking utilities
- ✅ `test/features/reflections/reflection_repository_test_with_firestore.dart` - Example tests
- ✅ `test/helpers/README.md` - Documentation

---

## Running Tests

```bash
# Run all tests
flutter test

# Run Firestore example tests
flutter test test/features/reflections/reflection_repository_test_with_firestore.dart

# Run with coverage
flutter test --coverage
```

---

**Status**: ✅ Firestore mocking setup complete and ready to use!






