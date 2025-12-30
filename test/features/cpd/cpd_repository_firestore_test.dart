import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:metanoia_flutter/features/cpd/data/cpd_entry.dart';
import '../../helpers/firestore_test_helper.dart' as test_helper;

void main() {
  group('CpdRepository Firestore Operations', () {
    late FakeFirebaseFirestore fakeFirestore;
    const testUserId = 'test-user-123';
    const testYear = '2024';

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
    });

    group('CRUD Operations', () {
      test('create CPD entry in Firestore with correct path structure', () async {
        final cpdData = test_helper.CpdTestData.createTestCpd(
          type: 'course',
          title: 'Advanced Clinical Course',
          hours: 8.0,
          date: DateTime(2024, 1, 15),
          notes: 'Excellent course on clinical skills',
        );

        final cpdRef = fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .collection('years')
            .doc(testYear)
            .collection('cpd');

        final docRef = cpdRef.doc('cpd-1');
        await docRef.set(cpdData);

        final doc = await docRef.get();
        expect(doc.exists, isTrue);
        expect(doc.data()!['type'], 'course');
        expect(doc.data()!['title'], 'Advanced Clinical Course');
        expect(doc.data()!['hours'], 8.0);
      });

      test('list CPD entries from Firestore ordered by date', () async {
        final cpdRef = fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .collection('years')
            .doc(testYear)
            .collection('cpd');

        await cpdRef.doc('cpd-1').set(
          test_helper.CpdTestData.createTestCpd(
            title: 'First CPD',
            date: DateTime(2024, 1, 1),
          ),
        );

        await cpdRef.doc('cpd-2').set(
          test_helper.CpdTestData.createTestCpd(
            title: 'Second CPD',
            date: DateTime(2024, 1, 15),
          ),
        );

        await cpdRef.doc('cpd-3').set(
          test_helper.CpdTestData.createTestCpd(
            title: 'Third CPD',
            date: DateTime(2024, 2, 1),
          ),
        );

        final snapshot = await cpdRef.get();
        expect(snapshot.docs.length, 3);

        final entries = snapshot.docs
            .map((doc) => CpdEntry.fromJson({
                  'id': doc.id,
                  ...doc.data(),
                }))
            .toList();

        // Sort by date descending (newest first)
        entries.sort((a, b) => b.date.compareTo(a.date));

        expect(entries[0].title, 'Third CPD');
        expect(entries[2].title, 'First CPD');
      });

      test('get CPD entry by ID from Firestore', () async {
        final cpdRef = fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .collection('years')
            .doc(testYear)
            .collection('cpd');

        final cpdData = test_helper.CpdTestData.createTestCpd(
          title: 'Get Me CPD',
        );

        await cpdRef.doc('cpd-1').set(cpdData);

        final doc = await cpdRef.doc('cpd-1').get();
        expect(doc.exists, isTrue);

        final entry = CpdEntry.fromJson({
          'id': doc.id,
          ...doc.data()!,
        });

        expect(entry.id, 'cpd-1');
        expect(entry.title, 'Get Me CPD');
      });

      test('update CPD entry in Firestore', () async {
        final cpdRef = fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .collection('years')
            .doc(testYear)
            .collection('cpd');

        final docRef = cpdRef.doc('cpd-1');
        await docRef.set(
          test_helper.CpdTestData.createTestCpd(
            title: 'Original Title',
            hours: 5.0,
          ),
        );

        await docRef.update({
          'title': 'Updated Title',
          'hours': 8.0,
        });

        final doc = await docRef.get();
        expect(doc.data()!['title'], 'Updated Title');
        expect(doc.data()!['hours'], 8.0);
      });

      test('delete CPD entry from Firestore', () async {
        final cpdRef = fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .collection('years')
            .doc(testYear)
            .collection('cpd');

        final docRef = cpdRef.doc('cpd-1');
        await docRef.set(test_helper.CpdTestData.createTestCpd());

        expect((await docRef.get()).exists, isTrue);

        await docRef.delete();

        expect((await docRef.get()).exists, isFalse);
      });
    });

    group('Data Serialization', () {
      test('CpdEntry toJson and fromJson maintains all fields', () {
        final autoTags = CpdAutoTags(
          suggestedType: 'course',
          domains: [1, 2],
          impact: 'Enhanced clinical skills',
        );

        final original = CpdEntry(
          id: 'test-id',
          type: CpdType.course,
          title: 'Test Course',
          hours: 8.5,
          date: DateTime(2024, 1, 15),
          notes: 'Test notes',
          linkedReflectionIds: ['reflection-1', 'reflection-2'],
          autoTags: autoTags,
        );

        final json = original.toJson();
        final restored = CpdEntry.fromJson(json);

        expect(restored.id, original.id);
        expect(restored.type, original.type);
        expect(restored.title, original.title);
        expect(restored.hours, original.hours);
        expect(restored.notes, original.notes);
        expect(restored.linkedReflectionIds, original.linkedReflectionIds);
        expect(restored.autoTags?.suggestedType, original.autoTags?.suggestedType);
        expect(restored.autoTags?.domains, original.autoTags?.domains);
        expect(restored.autoTags?.impact, original.autoTags?.impact);
      });

      test('CpdEntry handles all CPD types', () {
        final types = [
          CpdType.course,
          CpdType.reading,
          CpdType.audit,
          CpdType.teaching,
        ];

        for (final type in types) {
          final entry = CpdEntry(
            id: 'test-${type.name}',
            type: type,
            title: 'Test ${type.name}',
            hours: 5.0,
            date: DateTime.now(),
            linkedReflectionIds: [],
          );

          final json = entry.toJson();
          final restored = CpdEntry.fromJson(json);

          expect(restored.type, type);
        }
      });
    });

    group('Filtering', () {
      test('can filter CPD entries by type', () async {
        final cpdRef = fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .collection('years')
            .doc(testYear)
            .collection('cpd');

        await cpdRef.doc('cpd-1').set(
          test_helper.CpdTestData.createTestCpd(
            type: 'course',
            title: 'Course Entry',
          ),
        );

        await cpdRef.doc('cpd-2').set(
          test_helper.CpdTestData.createTestCpd(
            type: 'reading',
            title: 'Reading Entry',
          ),
        );

        await cpdRef.doc('cpd-3').set(
          test_helper.CpdTestData.createTestCpd(
            type: 'course',
            title: 'Another Course',
          ),
        );

        final snapshot = await cpdRef.get();
        final courseEntries = snapshot.docs
            .map((doc) => CpdEntry.fromJson({
                  'id': doc.id,
                  ...doc.data(),
                }))
            .where((e) => e.type == CpdType.course)
            .toList();

        expect(courseEntries.length, 2);
        expect(
          courseEntries.map((e) => e.title),
          containsAll(['Course Entry', 'Another Course']),
        );
      });

      test('can calculate total hours from CPD entries', () async {
        final cpdRef = fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .collection('years')
            .doc(testYear)
            .collection('cpd');

        await cpdRef.doc('cpd-1').set(
          test_helper.CpdTestData.createTestCpd(hours: 5.0),
        );

        await cpdRef.doc('cpd-2').set(
          test_helper.CpdTestData.createTestCpd(hours: 8.5),
        );

        await cpdRef.doc('cpd-3').set(
          test_helper.CpdTestData.createTestCpd(hours: 2.0),
        );

        final snapshot = await cpdRef.get();
        final totalHours = snapshot.docs
            .map((doc) => CpdEntry.fromJson({
                  'id': doc.id,
                  ...doc.data(),
                }))
            .fold<double>(0.0, (sum, entry) => sum + entry.hours);

        expect(totalHours, 15.5);
      });
    });

    group('Linking', () {
      test('CPD entry can link to multiple reflections', () async {
        final cpdRef = fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .collection('years')
            .doc(testYear)
            .collection('cpd');

        final cpdData = test_helper.CpdTestData.createTestCpd(
          title: 'Linked CPD',
          linkedReflectionIds: ['reflection-1', 'reflection-2', 'reflection-3'],
        );

        await cpdRef.doc('cpd-1').set(cpdData);

        final doc = await cpdRef.doc('cpd-1').get();
        final entry = CpdEntry.fromJson({
          'id': doc.id,
          ...doc.data()!,
        });

        expect(entry.linkedReflectionIds.length, 3);
        expect(entry.linkedReflectionIds, containsAll(['reflection-1', 'reflection-2', 'reflection-3']));
      });
    });
  });
}

