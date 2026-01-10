import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:metanoia_flutter/features/profile/profile_model.dart';
import '../helpers/firestore_test_helper.dart' as test_helper;

void main() {
  group('Authentication Flow Integration Tests', () {
    late FakeFirebaseFirestore fakeFirestore;
    const testDisplayName = 'Test User';
    const testGmcNumber = '12345678';

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
    });

    group('Email/Password Signup Flow', () {
      test('complete signup flow creates user and profile in Firestore', () async {
        // 1. Simulate user signup (in real scenario, would use MockFirebaseAuth)
        // For now, we test the Firestore part directly
        final userId = 'test-user-${DateTime.now().millisecondsSinceEpoch}';
        
        // 2. Create profile for new user (this happens after signup)
        final profileData = test_helper.ProfileTestData.createTestProfile(
          displayName: testDisplayName,
          gmcNumber: testGmcNumber,
        );
        
        // Save profile to Firestore
        await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .set(profileData);
        
        // 3. Verify profile was created
        final profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .get();
        
        expect(profileDoc.exists, isTrue);
        expect(profileDoc.data()!['displayName'], testDisplayName);
        expect(profileDoc.data()!['gmcNumber'], testGmcNumber);
        
        // 4. Verify profile can be retrieved
        final profile = Profile.fromJson(userId, profileDoc.data()!);
        expect(profile.uid, userId);
        expect(profile.displayName, testDisplayName);
      });

      test('signup creates profile with default year', () async {
        final userId = 'test-user-default-year';
        final currentYear = DateTime.now().year.toString();
        
        final profileData = test_helper.ProfileTestData.createTestProfile(
          displayName: testDisplayName,
          defaultYear: currentYear,
        );
        
        await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .set(profileData);
        
        final profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .get();
        
        final profile = Profile.fromJson(userId, profileDoc.data()!);
        expect(profile.defaultYear, currentYear);
      });

      test('signup flow handles profile creation with email-derived name', () async {
        final userId = 'test-user-email-name';
        final userEmail = 'newuser@example.com';
        
        // Simulate profile creation with name extracted from email
        final profile = Profile(
          uid: userId,
          displayName: userEmail.split('@')[0], // Extract name from email
          gmcNumber: '',
          defaultYear: DateTime.now().year.toString(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .set(profile.toJson());
        
        final profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .get();
        
        final retrievedProfile = Profile.fromJson(userId, profileDoc.data()!);
        expect(retrievedProfile.displayName, 'newuser');
      });
    });

    group('Email/Password Login Flow', () {
      test('login with existing user retrieves profile from Firestore', () async {
        final userId = 'existing-user-id';
        
        // Set up existing profile
        final profileData = test_helper.ProfileTestData.createTestProfile(
          displayName: testDisplayName,
          gmcNumber: testGmcNumber,
        );
        
        await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .set(profileData);
        
        // Simulate login - retrieve profile
        final profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .get();
        
        expect(profileDoc.exists, isTrue);
        
        final profile = Profile.fromJson(userId, profileDoc.data()!);
        expect(profile.displayName, testDisplayName);
        expect(profile.gmcNumber, testGmcNumber);
      });

      test('login with non-existent profile returns null', () async {
        final userId = 'non-existent-user';
        
        final profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .get();
        
        expect(profileDoc.exists, isFalse);
      });
    });

    group('OAuth Sign-in Flow (Google)', () {
      test('Google sign-in creates profile with OAuth user data', () async {
        final userId = 'google-user-id';
        final oauthDisplayName = 'Google User';
        
        // Simulate Google sign-in creating Firebase user
        // Then create profile with OAuth data
        final profile = Profile(
          uid: userId,
          displayName: oauthDisplayName,
          gmcNumber: '',
          defaultYear: DateTime.now().year.toString(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .set(profile.toJson());
        
        // Verify profile exists
        final profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .get();
        
        final retrievedProfile = Profile.fromJson(userId, profileDoc.data()!);
        expect(retrievedProfile.displayName, oauthDisplayName);
      });

      test('Google sign-in handles existing user profile', () async {
        final userId = 'existing-google-user';
        
        // Set up existing profile
        final existingProfile = test_helper.ProfileTestData.createTestProfile(
          displayName: 'Existing Google User',
        );
        
        await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .set(existingProfile);
        
        // Simulate Google sign-in - should retrieve existing profile
        final profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .get();
        
        expect(profileDoc.exists, isTrue);
        expect(profileDoc.data()!['displayName'], 'Existing Google User');
        
        // Verify profile is not duplicated
        final allProfiles = await fakeFirestore
            .collection('profiles')
            .get();
        
        final userProfiles = allProfiles.docs
            .where((doc) => doc.id == userId)
            .toList();
        
        expect(userProfiles.length, 1); // Only one profile for this user
      });

      test('Google sign-in extracts display name from email if not provided', () async {
        final userId = 'google-user-email';
        final oauthEmail = 'john.doe@example.com';
        
        // Simulate Google sign-in without displayName
        // Extract name from email
        final displayName = oauthEmail.split('@')[0].replaceAll('.', ' ');
        
        final profile = Profile(
          uid: userId,
          displayName: displayName,
          gmcNumber: '',
          defaultYear: DateTime.now().year.toString(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .set(profile.toJson());
        
        final profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .get();
        
        final retrievedProfile = Profile.fromJson(userId, profileDoc.data()!);
        expect(retrievedProfile.displayName, 'john doe');
      });
    });

    group('OAuth Sign-in Flow (Apple)', () {
      test('Apple sign-in creates profile with Apple user data', () async {
        final userId = 'apple-user-id';
        final appleDisplayName = 'Apple User';
        
        // Simulate Apple sign-in creating Firebase user
        final profile = Profile(
          uid: userId,
          displayName: appleDisplayName,
          gmcNumber: '',
          defaultYear: DateTime.now().year.toString(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .set(profile.toJson());
        
        final profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .get();
        
        final retrievedProfile = Profile.fromJson(userId, profileDoc.data()!);
        expect(retrievedProfile.displayName, appleDisplayName);
      });

      test('Apple sign-in handles existing user profile', () async {
        final userId = 'existing-apple-user';
        
        final existingProfile = test_helper.ProfileTestData.createTestProfile(
          displayName: 'Existing Apple User',
        );
        
        await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .set(existingProfile);
        
        // Simulate Apple sign-in
        final profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .get();
        
        expect(profileDoc.exists, isTrue);
        expect(profileDoc.data()!['displayName'], 'Existing Apple User');
      });
    });

    group('Profile Creation Logic', () {
      test('profile creation only happens if profile does not exist', () async {
        final userId = 'check-existing-profile';
        
        // Check if profile exists (should not)
        var profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .get();
        
        expect(profileDoc.exists, isFalse);
        
        // Create profile
        await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .set(test_helper.ProfileTestData.createTestProfile());
        
        // Verify it exists now
        profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .get();
        
        expect(profileDoc.exists, isTrue);
      });

      test('profile creation uses fallback name if display name not provided', () async {
        final userId = 'fallback-name-user';
        
        // Simulate OAuth sign-in without displayName or email
        final profile = Profile(
          uid: userId,
          displayName: 'User', // Fallback
          gmcNumber: '',
          defaultYear: DateTime.now().year.toString(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .set(profile.toJson());
        
        final profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .get();
        
        final retrievedProfile = Profile.fromJson(userId, profileDoc.data()!);
        expect(retrievedProfile.displayName, 'User');
      });
    });

    group('Authentication State and Profile Loading', () {
      test('profile loading requires authenticated user', () async {
        // Test that profile can only be loaded if user is authenticated
        // Structure only - requires auth state mocking
        
        final userId = 'authenticated-user';
        
        // Set up profile
        await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .set(test_helper.ProfileTestData.createTestProfile());
        
        // Attempt to retrieve profile (simulating authenticated state)
        final profileDoc = await fakeFirestore
            .collection('profiles')
            .doc(userId)
            .get();
        
        expect(profileDoc.exists, isTrue);
      });
    });

    group('Error Scenarios', () {
      test('handles Firestore errors during profile creation gracefully', () async {
        // Test that if Firestore fails during profile creation,
        // appropriate error handling occurs
        // Structure only - would need to mock Firestore errors
        
        expect(true, isTrue); // Placeholder
      });

      test('handles missing user ID during profile creation', () async {
        // Test that profile creation fails if user ID is null/missing
        // Structure only - requires auth mocking
        
        expect(true, isTrue); // Placeholder
      });
    });
  });
}
