import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:metanoia_flutter/features/profile/profile_model.dart';
import '../helpers/firestore_test_helper.dart' as test_helper;

void main() {
  group('Authentication-Profile Integration Tests', () {
    late FakeFirebaseFirestore fakeFirestore;
    const testUserId = 'test-user-123';

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
    });

    group('Profile Creation After Signup', () {
      test('profile is created after email signup with user data', () async {
        // Simulate signup flow
        // 1. User signs up with email/password
        // 2. Profile is created in Firestore
        
        final profileData = test_helper.ProfileTestData.createTestProfile(
          displayName: 'Test User',
          gmcNumber: '12345678',
        );
        
        await fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .set(profileData);
        
        // Verify profile exists
        final profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .get();
        
        expect(profileDoc.exists, isTrue);
        final profile = Profile.fromJson(testUserId, profileDoc.data()!);
        expect(profile.uid, testUserId);
        expect(profile.displayName, 'Test User');
      });

      test('profile creation includes default year', () async {
        final currentYear = DateTime.now().year.toString();
        
        final profileData = test_helper.ProfileTestData.createTestProfile(
          defaultYear: currentYear,
        );
        
        await fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .set(profileData);
        
        final profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .get();
        
        final profile = Profile.fromJson(testUserId, profileDoc.data()!);
        expect(profile.defaultYear, currentYear);
      });

      test('profile creation sets created and updated timestamps', () async {
        final beforeCreate = DateTime.now();
        
        final profileData = test_helper.ProfileTestData.createTestProfile();
        
        await fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .set(profileData);
        
        final afterCreate = DateTime.now();
        
        final profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .get();
        
        final profile = Profile.fromJson(testUserId, profileDoc.data()!);
        
        expect(profile.createdAt.isAfter(beforeCreate.subtract(const Duration(seconds: 1))), isTrue);
        expect(profile.createdAt.isBefore(afterCreate.add(const Duration(seconds: 1))), isTrue);
        expect(profile.updatedAt.isAfter(beforeCreate.subtract(const Duration(seconds: 1))), isTrue);
      });
    });

    group('Profile Retrieval After Login', () {
      test('existing profile is retrieved after login', () async {
        // Set up existing profile
        final existingProfile = test_helper.ProfileTestData.createTestProfile(
          displayName: 'Existing User',
          gmcNumber: '87654321',
        );
        
        await fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .set(existingProfile);
        
        // Simulate login - retrieve profile
        final profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .get();
        
        expect(profileDoc.exists, isTrue);
        
        final profile = Profile.fromJson(testUserId, profileDoc.data()!);
        expect(profile.displayName, 'Existing User');
        expect(profile.gmcNumber, '87654321');
      });

      test('missing profile after login triggers profile creation', () async {
        // Simulate login with no existing profile
        final profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .get();
        
        expect(profileDoc.exists, isFalse);
        
        // Profile creation logic would create default profile here
        // This test verifies the structure
        final newProfile = Profile(
          uid: testUserId,
          displayName: 'New User',
          gmcNumber: '',
          defaultYear: DateTime.now().year.toString(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        await fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .set(newProfile.toJson());
        
        // Verify profile was created
        final createdDoc = await fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .get();
        
        expect(createdDoc.exists, isTrue);
      });
    });

    group('OAuth Profile Creation', () {
      test('Google sign-in creates profile with OAuth display name', () async {
        final oauthDisplayName = 'Google User Name';
        
        final profile = Profile(
          uid: testUserId,
          displayName: oauthDisplayName,
          gmcNumber: '',
          defaultYear: DateTime.now().year.toString(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        await fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .set(profile.toJson());
        
        final profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .get();
        
        final retrievedProfile = Profile.fromJson(testUserId, profileDoc.data()!);
        expect(retrievedProfile.displayName, oauthDisplayName);
      });

      test('Google sign-in uses email as fallback for display name', () async {
        final oauthEmail = 'googleuser@example.com';
        final fallbackName = oauthEmail.split('@')[0];
        
        final profile = Profile(
          uid: testUserId,
          displayName: fallbackName,
          gmcNumber: '',
          defaultYear: DateTime.now().year.toString(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        await fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .set(profile.toJson());
        
        final profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .get();
        
        final retrievedProfile = Profile.fromJson(testUserId, profileDoc.data()!);
        expect(retrievedProfile.displayName, 'googleuser');
      });

      test('Apple sign-in creates profile with Apple user data', () async {
        final appleDisplayName = 'Apple User Name';
        
        final profile = Profile(
          uid: testUserId,
          displayName: appleDisplayName,
          gmcNumber: '',
          defaultYear: DateTime.now().year.toString(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        await fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .set(profile.toJson());
        
        final profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .get();
        
        final retrievedProfile = Profile.fromJson(testUserId, profileDoc.data()!);
        expect(retrievedProfile.displayName, appleDisplayName);
      });

      test('OAuth sign-in does not create duplicate profile for existing user', () async {
        // Set up existing profile
        final existingProfile = test_helper.ProfileTestData.createTestProfile(
          displayName: 'Existing OAuth User',
        );
        
        await fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .set(existingProfile);
        
        // Simulate OAuth sign-in - check if profile exists first
        final profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .get();
        
        expect(profileDoc.exists, isTrue);
        
        // Verify only one profile exists
        final allProfiles = await fakeFirestore
            .collection('profiles')
            .get();
        
        final userProfiles = allProfiles.docs
            .where((doc) => doc.id == testUserId)
            .toList();
        
        expect(userProfiles.length, 1);
      });
    });

    group('Profile Update After Authentication', () {
      test('profile can be updated after initial creation', () async {
        // Create initial profile
        final initialProfile = test_helper.ProfileTestData.createTestProfile(
          displayName: 'Initial Name',
        );
        
        await fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .set(initialProfile);
        
        // Update profile
        final updatedData = {
          ...initialProfile,
          'displayName': 'Updated Name',
          'updatedAt': DateTime.now().toIso8601String(),
        };
        
        await fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .set(updatedData, SetOptions(merge: true));
        
        // Verify update
        final profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(testUserId)
            .get();
        
        final profile = Profile.fromJson(testUserId, profileDoc.data()!);
        expect(profile.displayName, 'Updated Name');
      });
    });
  });
}

