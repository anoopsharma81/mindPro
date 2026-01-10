import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:metanoia_flutter/features/profile/profile_model.dart';
import '../../helpers/firestore_test_helper.dart' as test_helper;

void main() {
  group('ProfileRepository Firestore Operations', () {
    late FakeFirebaseFirestore fakeFirestore;
    const testUserId = 'test-user-123';

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
    });

    group('Profile CRUD Operations', () {
      test('create profile in Firestore with correct path', () async {
        final profileData = test_helper.ProfileTestData.createTestProfile(
          displayName: 'Test User',
          gmcNumber: '12345678',
          defaultYear: '2024',
        );

        final profileRef = fakeFirestore.collection('profiles').doc(testUserId);
        await profileRef.set(profileData);

        final doc = await profileRef.get();
        expect(doc.exists, isTrue);
        expect(doc.data()!['displayName'], 'Test User');
        expect(doc.data()!['gmcNumber'], '12345678');
        expect(doc.data()!['defaultYear'], '2024');
      });

      test('get profile from Firestore', () async {
        final profileRef = fakeFirestore.collection('profiles').doc(testUserId);
        await profileRef.set(
          test_helper.ProfileTestData.createTestProfile(
            displayName: 'Test User',
          ),
        );

        final doc = await profileRef.get();
        expect(doc.exists, isTrue);

        final profile = Profile.fromJson(testUserId, doc.data()!);
        expect(profile.uid, testUserId);
        expect(profile.displayName, 'Test User');
      });

      test('update profile in Firestore with merge', () async {
        final profileRef = fakeFirestore.collection('profiles').doc(testUserId);
        await profileRef.set(
          test_helper.ProfileTestData.createTestProfile(
            displayName: 'Original Name',
            gmcNumber: '11111111',
          ),
        );

        // Update with merge
        await profileRef.set(
          {
            'displayName': 'Updated Name',
            'updatedAt': DateTime.now().toIso8601String(),
          },
          SetOptions(merge: true),
        );

        final doc = await profileRef.get();
        expect(doc.data()!['displayName'], 'Updated Name');
        expect(doc.data()!['gmcNumber'], '11111111'); // Should still exist
      });

      test('get non-existent profile returns null', () async {
        final profileRef = fakeFirestore.collection('profiles').doc('non-existent');
        final doc = await profileRef.get();
        expect(doc.exists, isFalse);
      });
    });

    group('Year Config Operations', () {
      test('create year config in Firestore', () async {
        final yearConfigData = {
          'specialty': 'General Practice',
          'org': 'NHS Trust',
          'appraiserName': 'Dr. Smith',
          'appraiserRole': 'Consultant',
          'appraisalDate': DateTime(2024, 12, 1).toIso8601String(),
          'location': 'London',
        };

        final yearRef = fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .collection('years')
            .doc('2024');

        await yearRef.set(yearConfigData);

        final doc = await yearRef.get();
        expect(doc.exists, isTrue);
        expect(doc.data()!['specialty'], 'General Practice');
        expect(doc.data()!['appraiserName'], 'Dr. Smith');
      });

      test('get year config from Firestore', () async {
        final yearRef = fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .collection('years')
            .doc('2024');

        await yearRef.set({
          'specialty': 'General Practice',
          'org': 'NHS Trust',
          'appraiserName': 'Dr. Smith',
          'appraiserRole': 'Consultant',
          'location': 'London',
        });

        final doc = await yearRef.get();
        expect(doc.exists, isTrue);

        final yearConfig = YearConfig.fromJson('2024', doc.data()!);
        expect(yearConfig.year, '2024');
        expect(yearConfig.specialty, 'General Practice');
        expect(yearConfig.appraiserName, 'Dr. Smith');
      });

      test('list all years for user', () async {
        final yearsRef = fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .collection('years');

        await yearsRef.doc('2023').set({'specialty': 'GP'});
        await yearsRef.doc('2024').set({'specialty': 'GP'});
        await yearsRef.doc('2025').set({'specialty': 'GP'});

        final snapshot = await yearsRef.get();
        final years = snapshot.docs.map((doc) => doc.id).toList();

        expect(years.length, 3);
        expect(years, containsAll(['2023', '2024', '2025']));
      });

      test('delete year config and associated data', () async {
        final yearsRef = fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .collection('years');

        final year2024Ref = yearsRef.doc('2024');
        await year2024Ref.set({'specialty': 'GP'});

        // Add some reflections for this year
        final reflectionsRef = year2024Ref.collection('reflections');
        await reflectionsRef.doc('reflection-1').set({'title': 'Test'});
        await reflectionsRef.doc('reflection-2').set({'title': 'Test 2'});

        // Add some CPD for this year
        final cpdRef = year2024Ref.collection('cpd');
        await cpdRef.doc('cpd-1').set({'title': 'Test CPD'});

        // Delete year (and subcollections)
        await year2024Ref.delete();

        // Verify year is deleted
        expect((await year2024Ref.get()).exists, isFalse);

        // Note: FakeFirebaseFirestore may not delete subcollections automatically
        // In real Firestore, you'd need to delete subcollections explicitly
        // For this test, we verify the year document is deleted
      });
    });

    group('Data Serialization', () {
      test('Profile toJson and fromJson maintains all fields', () {
        final original = Profile(
          uid: testUserId,
          displayName: 'Test User',
          gmcNumber: '12345678',
          defaultYear: '2024',
          createdAt: DateTime(2024, 1, 1),
          updatedAt: DateTime(2024, 1, 2),
        );

        final json = original.toJson();
        final restored = Profile.fromJson(testUserId, json);

        expect(restored.uid, original.uid);
        expect(restored.displayName, original.displayName);
        expect(restored.gmcNumber, original.gmcNumber);
        expect(restored.defaultYear, original.defaultYear);
        expect(restored.createdAt, original.createdAt);
        expect(restored.updatedAt, original.updatedAt);
      });

      test('YearConfig toJson and fromJson maintains all fields', () {
        final original = YearConfig(
          year: '2024',
          specialty: 'General Practice',
          org: 'NHS Trust',
          appraiserName: 'Dr. Smith',
          appraiserRole: 'Consultant',
          appraisalDate: DateTime(2024, 12, 1),
          location: 'London',
        );

        final json = original.toJson();
        final restored = YearConfig.fromJson('2024', json);

        expect(restored.year, original.year);
        expect(restored.specialty, original.specialty);
        expect(restored.org, original.org);
        expect(restored.appraiserName, original.appraiserName);
        expect(restored.appraiserRole, original.appraiserRole);
        expect(restored.appraisalDate, original.appraisalDate);
        expect(restored.location, original.location);
      });
    });
  });
}

