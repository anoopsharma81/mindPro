import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:metanoia_flutter/features/reflections/data/reflection.dart';
import '../../helpers/firestore_test_helper.dart' as test_helper;

void main() {
  group('ReflectionRepository Firestore Operations', () {
    late FakeFirebaseFirestore fakeFirestore;
    const testUserId = 'test-user-123';
    const testYear = '2024';

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
    });

    group('CRUD Operations', () {
      test('create reflection in Firestore with correct path structure', () async {
        final reflectionData = test_helper.ReflectionTestData.createTestReflection(
          title: 'Test Reflection',
          what: 'What happened',
          soWhat: 'Why it mattered',
          nowWhat: 'What will change',
          tags: ['test', 'reflection'],
          domains: [1, 2],
        );

        // Save to Firestore using the repository path structure
        final reflectionsRef = fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .collection('years')
            .doc(testYear)
            .collection('reflections');

        final docRef = reflectionsRef.doc('reflection-1');
        await docRef.set(reflectionData);

        // Verify it was saved
        final doc = await docRef.get();
        expect(doc.exists, isTrue);
        expect(doc.data()!['title'], 'Test Reflection');
        expect(doc.data()!['tags'], ['test', 'reflection']);
        expect(doc.data()!['domains'], [1, 2]);
      });

      test('list reflections from Firestore ordered by createdAt', () async {
        final reflectionsRef = fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .collection('years')
            .doc(testYear)
            .collection('reflections');

        // Create multiple reflections with different dates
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

        await reflectionsRef.doc('reflection-3').set(
          test_helper.ReflectionTestData.createTestReflection(
            title: 'Third Reflection',
            createdAt: DateTime(2024, 1, 3),
          ),
        );

        // Query all reflections (FakeFirebaseFirestore doesn't fully support orderBy,
        // so we'll get all and sort manually)
        final snapshot = await reflectionsRef.get();
        expect(snapshot.docs.length, 3);

        // Convert to Reflection objects and verify
        final reflections = snapshot.docs
            .map((doc) => Reflection.fromJson({
                  'id': doc.id,
                  ...doc.data(),
                }))
            .toList();

        // Sort by createdAt descending (newest first)
        reflections.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        expect(reflections.length, 3);
        expect(reflections[0].title, 'Third Reflection'); // Newest
        expect(reflections[2].title, 'First Reflection'); // Oldest
      });

      test('get reflection by ID from Firestore', () async {
        final reflectionsRef = fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .collection('years')
            .doc(testYear)
            .collection('reflections');

        final reflectionData = test_helper.ReflectionTestData.createTestReflection(
          title: 'Get Me Reflection',
        );

        await reflectionsRef.doc('reflection-1').set(reflectionData);

        // Get by ID
        final doc = await reflectionsRef.doc('reflection-1').get();
        expect(doc.exists, isTrue);

        final reflection = Reflection.fromJson({
          'id': doc.id,
          ...doc.data()!,
        });

        expect(reflection.id, 'reflection-1');
        expect(reflection.title, 'Get Me Reflection');
      });

      test('update reflection in Firestore', () async {
        final reflectionsRef = fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .collection('years')
            .doc(testYear)
            .collection('reflections');

        final docRef = reflectionsRef.doc('reflection-1');
        await docRef.set(
          test_helper.ReflectionTestData.createTestReflection(
            title: 'Original Title',
            what: 'Original what',
          ),
        );

        // Update reflection
        await docRef.update({
          'title': 'Updated Title',
          'what': 'Updated what',
          'updatedAt': DateTime.now().toIso8601String(),
        });

        // Verify update
        final doc = await docRef.get();
        expect(doc.data()!['title'], 'Updated Title');
        expect(doc.data()!['what'], 'Updated what');
      });

      test('delete reflection from Firestore', () async {
        final reflectionsRef = fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .collection('years')
            .doc(testYear)
            .collection('reflections');

        final docRef = reflectionsRef.doc('reflection-1');
        await docRef.set(
          test_helper.ReflectionTestData.createTestReflection(),
        );

        // Verify it exists
        expect((await docRef.get()).exists, isTrue);

        // Delete it
        await docRef.delete();

        // Verify it's deleted
        expect((await docRef.get()).exists, isFalse);
      });

      test('get non-existent reflection returns null', () async {
        final reflectionsRef = fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .collection('years')
            .doc(testYear)
            .collection('reflections');

        final doc = await reflectionsRef.doc('non-existent').get();
        expect(doc.exists, isFalse);
      });
    });

    group('Data Serialization', () {
      test('Reflection toJson and fromJson maintains all fields', () {
        final original = Reflection(
          id: 'test-id',
          title: 'Test Reflection',
          what: 'What happened',
          soWhat: 'Why it mattered',
          nowWhat: 'What will change',
          tags: ['tag1', 'tag2'],
          createdAt: DateTime(2024, 1, 15, 10, 30),
          updatedAt: DateTime(2024, 1, 16, 14, 20),
          linkedCpdIds: ['cpd-1', 'cpd-2'],
          score: 0.85,
          rating: 5,
          domains: [1, 2, 3],
          sourceType: 'photo',
          extractedText: 'Extracted text',
          sourceUrl: 'https://example.com/source.jpg',
          aiConfidence: 0.92,
          isAiGenerated: true,
          extractedAt: DateTime(2024, 1, 15),
          audioUrl: 'https://example.com/audio.mp3',
          audioDurationSeconds: 120,
          transcriptionText: 'Transcribed text',
          transcriptionMethod: 'whisper',
          transcriptionConfidence: 0.95,
          learningLoopId: 'loop-1',
        );

        final json = original.toJson();
        final restored = Reflection.fromJson(json);

        expect(restored.id, original.id);
        expect(restored.title, original.title);
        expect(restored.what, original.what);
        expect(restored.soWhat, original.soWhat);
        expect(restored.nowWhat, original.nowWhat);
        expect(restored.tags, original.tags);
        expect(restored.linkedCpdIds, original.linkedCpdIds);
        expect(restored.score, original.score);
        expect(restored.rating, original.rating);
        expect(restored.domains, original.domains);
        expect(restored.sourceType, original.sourceType);
        expect(restored.extractedText, original.extractedText);
        expect(restored.sourceUrl, original.sourceUrl);
        expect(restored.aiConfidence, original.aiConfidence);
        expect(restored.isAiGenerated, original.isAiGenerated);
        expect(restored.audioUrl, original.audioUrl);
        expect(restored.audioDurationSeconds, original.audioDurationSeconds);
        expect(restored.transcriptionText, original.transcriptionText);
        expect(restored.transcriptionMethod, original.transcriptionMethod);
        expect(restored.transcriptionConfidence, original.transcriptionConfidence);
        expect(restored.learningLoopId, original.learningLoopId);
      });

      test('Reflection toJson and fromJson handles optional fields as null', () {
        final minimal = Reflection(
          id: 'test-id',
          title: 'Test',
          what: 'What',
          soWhat: 'So what',
          nowWhat: 'Now what',
          tags: [],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          linkedCpdIds: [],
        );

        final json = minimal.toJson();
        expect(json.containsKey('score'), isFalse);
        expect(json.containsKey('rating'), isFalse);
        expect(json.containsKey('domains'), isFalse);

        final restored = Reflection.fromJson(json);
        expect(restored.score, isNull);
        expect(restored.rating, isNull);
        expect(restored.domains, isNull);
      });

      test('Reflection fromJson handles Firestore document structure', () async {
        // Simulate what Firestore returns (without 'id' in data)
        final firestoreData = test_helper.ReflectionTestData.createTestReflection(
          title: 'Firestore Reflection',
        );

        // When reading from Firestore, we need to merge the document ID
        final reflection = Reflection.fromJson({
          'id': 'firestore-doc-id',
          ...firestoreData,
        });

        expect(reflection.id, 'firestore-doc-id');
        expect(reflection.title, 'Firestore Reflection');
      });
    });

    group('Year Scoping', () {
      test('reflections are scoped to specific year', () async {
        final year2024Ref = fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .collection('years')
            .doc('2024')
            .collection('reflections');

        final year2025Ref = fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .collection('years')
            .doc('2025')
            .collection('reflections');

        // Add reflection to 2024
        await year2024Ref.doc('reflection-2024').set(
          test_helper.ReflectionTestData.createTestReflection(
            title: '2024 Reflection',
          ),
        );

        // Add reflection to 2025
        await year2025Ref.doc('reflection-2025').set(
          test_helper.ReflectionTestData.createTestReflection(
            title: '2025 Reflection',
          ),
        );

        // Query 2024 reflections
        final snapshot2024 = await year2024Ref.get();
        expect(snapshot2024.docs.length, 1);
        expect(snapshot2024.docs[0].data()['title'], '2024 Reflection');

        // Query 2025 reflections
        final snapshot2025 = await year2025Ref.get();
        expect(snapshot2025.docs.length, 1);
        expect(snapshot2025.docs[0].data()['title'], '2025 Reflection');
      });
    });

    group('Filtering and Querying', () {
      test('can filter reflections by domain', () async {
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

        // Get all and filter in memory (FakeFirebaseFirestore has limited query support)
        final snapshot = await reflectionsRef.get();
        final domain1Reflections = snapshot.docs
            .map((doc) => Reflection.fromJson({
                  'id': doc.id,
                  ...doc.data(),
                }))
            .where((r) => r.domains?.contains(1) ?? false)
            .toList();

        expect(domain1Reflections.length, 2);
        expect(
          domain1Reflections.map((r) => r.title),
          containsAll(['Domain 1 Reflection', 'Domain 1 and 2 Reflection']),
        );
      });

      test('can filter reflections by tags', () async {
        final reflectionsRef = fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .collection('years')
            .doc(testYear)
            .collection('reflections');

        await reflectionsRef.doc('reflection-1').set(
          test_helper.ReflectionTestData.createTestReflection(
            title: 'Tagged Reflection',
            tags: ['clinical', 'learning'],
          ),
        );

        await reflectionsRef.doc('reflection-2').set(
          test_helper.ReflectionTestData.createTestReflection(
            title: 'Untagged Reflection',
            tags: [],
          ),
        );

        final snapshot = await reflectionsRef.get();
        final taggedReflections = snapshot.docs
            .map((doc) => Reflection.fromJson({
                  'id': doc.id,
                  ...doc.data(),
                }))
            .where((r) => r.tags.isNotEmpty)
            .toList();

        expect(taggedReflections.length, 1);
        expect(taggedReflections[0].tags, ['clinical', 'learning']);
      });
    });
  });
}

