import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:metanoia_flutter/features/reflections/data/reflection.dart';
import '../../helpers/firestore_test_helper.dart' as test_helper;

void main() {
  group('ReflectionRepository with FakeFirestore', () {
    late FakeFirebaseFirestore fakeFirestore;
    late test_helper.FirestoreTestHelper helper;
    const testUserId = 'test-user-123';
    const testYear = '2024';

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
      helper = test_helper.FirestoreTestHelper(
        fakeFirestore: fakeFirestore,
        testUserId: testUserId,
      );
    });

    test('can create and retrieve reflection from fake Firestore', () async {
      // Set up test data
      final reflectionData = test_helper.ReflectionTestData.createTestReflection(
        id: 'reflection-1',
        title: 'Test Reflection',
        what: 'What happened',
        soWhat: 'Why it mattered',
        nowWhat: 'What will change',
      );

      // Add to fake Firestore
      await fakeFirestore
          .collection('profiles')
          .doc(testUserId)
          .collection('years')
          .doc(testYear)
          .collection('reflections')
          .doc('reflection-1')
          .set(reflectionData);

      // Retrieve from fake Firestore
      final doc = await fakeFirestore
          .collection('profiles')
          .doc(testUserId)
          .collection('years')
          .doc(testYear)
          .collection('reflections')
          .doc('reflection-1')
          .get();

      expect(doc.exists, isTrue);
      expect(doc.data()!['title'], 'Test Reflection');
      expect(doc.data()!['what'], 'What happened');
    });

    test('can list multiple reflections from fake Firestore', () async {
      // Set up multiple test reflections
      final reflectionsRef = fakeFirestore
          .collection('profiles')
          .doc(testUserId)
          .collection('years')
          .doc(testYear)
          .collection('reflections');

      await reflectionsRef.doc('reflection-1').set(
        test_helper.ReflectionTestData.createTestReflection(
          title: 'First Reflection',
          createdAt: DateTime(2024, 1, 1),
        ),
      );

      await reflectionsRef.doc('reflection-2').set(
        test_helper.ReflectionTestData.createTestReflection(
          title: 'Second Reflection',
          createdAt: DateTime(2024, 1, 2),
        ),
      );

      // Query all reflections
      final snapshot = await reflectionsRef.get();

      expect(snapshot.docs.length, 2);
      expect(snapshot.docs[0].data()['title'], isIn(['First Reflection', 'Second Reflection']));
      expect(snapshot.docs[1].data()['title'], isIn(['First Reflection', 'Second Reflection']));
    });

    test('can update reflection in fake Firestore', () async {
      // Create initial reflection
      final reflectionRef = fakeFirestore
          .collection('profiles')
          .doc(testUserId)
          .collection('years')
          .doc(testYear)
          .collection('reflections')
          .doc('reflection-1');

      await reflectionRef.set(
        test_helper.ReflectionTestData.createTestReflection(
          title: 'Original Title',
        ),
      );

      // Update reflection
      await reflectionRef.update({
        'title': 'Updated Title',
        'updatedAt': DateTime.now().toIso8601String(),
      });

      // Verify update
      final doc = await reflectionRef.get();
      expect(doc.data()!['title'], 'Updated Title');
    });

    test('can delete reflection from fake Firestore', () async {
      // Create reflection
      final reflectionRef = fakeFirestore
          .collection('profiles')
          .doc(testUserId)
          .collection('years')
          .doc(testYear)
          .collection('reflections')
          .doc('reflection-1');

      await reflectionRef.set(
        test_helper.ReflectionTestData.createTestReflection(),
      );

      // Verify it exists
      expect((await reflectionRef.get()).exists, isTrue);

      // Delete it
      await reflectionRef.delete();

      // Verify it's deleted
      expect((await reflectionRef.get()).exists, isFalse);
    });

    test('can query reflections with filters', () async {
      // Set up test data with domains
      final reflectionsRef = fakeFirestore
          .collection('profiles')
          .doc(testUserId)
          .collection('years')
          .doc(testYear)
          .collection('reflections');

      await reflectionsRef.doc('reflection-1').set(
        test_helper.ReflectionTestData.createTestReflection(
          title: 'Domain 1 Reflection',
          domains: [1],
        ),
      );

      await reflectionsRef.doc('reflection-2').set(
        test_helper.ReflectionTestData.createTestReflection(
          title: 'Domain 2 Reflection',
          domains: [2],
        ),
      );

      await reflectionsRef.doc('reflection-3').set(
        test_helper.ReflectionTestData.createTestReflection(
          title: 'Domain 1 and 2 Reflection',
          domains: [1, 2],
        ),
      );

      // Get all reflections
      final allSnapshot = await reflectionsRef.get();
      expect(allSnapshot.docs.length, 3);

      // Note: FakeFirebaseFirestore has limited query support
      // For complex queries, you'd need to filter in memory
      final allReflections = allSnapshot.docs
          .map((doc) => doc.data())
          .where((data) => (data['domains'] as List?)?.contains(1) ?? false)
          .toList();

      expect(allReflections.length, 2); // reflection-1 and reflection-3
    });

    // NOTE: To test ReflectionRepository directly, we need to refactor it
    // to accept FirestoreService as a dependency, or make FirestoreService
    // accept FirebaseFirestore as a constructor parameter.
    //
    // Current structure makes it difficult to inject the fake Firestore.
    // These tests demonstrate the fake Firestore functionality.
  });
}

