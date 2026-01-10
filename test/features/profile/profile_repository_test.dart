import 'package:flutter_test/flutter_test.dart';
import 'package:metanoia_flutter/features/profile/profile_model.dart';

void main() {
  group('ProfileRepository Tests', () {
    // Note: These tests require mocking Firestore
    // Full implementation would use fake_cloud_firestore or similar

    test('createProfile creates profile with required fields', () {
      final profile = Profile(
        uid: 'test-uid',
        displayName: 'Test User',
        gmcNumber: '12345678',
        defaultYear: '2024',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(profile.uid, 'test-uid');
      expect(profile.displayName, 'Test User');
      expect(profile.gmcNumber, '12345678');
      expect(profile.defaultYear, '2024');
    });

    test('profile copyWith updates only specified fields', () {
      final original = Profile(
        uid: 'test-uid',
        displayName: 'Original Name',
        gmcNumber: '12345678',
        defaultYear: '2024',
        createdAt: DateTime(2024, 1, 1),
        updatedAt: DateTime(2024, 1, 1),
      );

      final updated = original.copyWith(
        displayName: 'Updated Name',
        updatedAt: DateTime(2024, 1, 2),
      );

      expect(updated.uid, original.uid); // Unchanged
      expect(updated.displayName, 'Updated Name'); // Changed
      expect(updated.gmcNumber, original.gmcNumber); // Unchanged
      expect(updated.defaultYear, original.defaultYear); // Unchanged
      expect(updated.createdAt, original.createdAt); // Unchanged
    });

    test('profile toJson and fromJson maintain data integrity', () {
      final original = Profile(
        uid: 'test-uid',
        displayName: 'Test User',
        gmcNumber: '12345678',
        defaultYear: '2024',
        createdAt: DateTime(2024, 1, 1, 12, 0, 0),
        updatedAt: DateTime(2024, 1, 2, 12, 0, 0),
      );

      final json = original.toJson();
      final restored = Profile.fromJson('test-uid', json);

      expect(restored.uid, original.uid);
      expect(restored.displayName, original.displayName);
      expect(restored.gmcNumber, original.gmcNumber);
      expect(restored.defaultYear, original.defaultYear);
    });

    test('yearConfig creates year configuration with required fields', () {
      final yearConfig = YearConfig(
        year: '2024',
        specialty: 'General Practice',
        org: 'NHS Trust',
        appraiserName: 'Dr. Smith',
        appraiserRole: 'Consultant',
        appraisalDate: DateTime(2024, 12, 1),
        location: 'London',
      );

      expect(yearConfig.year, '2024');
      expect(yearConfig.specialty, 'General Practice');
      expect(yearConfig.org, 'NHS Trust');
      expect(yearConfig.appraiserName, 'Dr. Smith');
      expect(yearConfig.appraiserRole, 'Consultant');
      expect(yearConfig.location, 'London');
    });

    test('yearConfig copyWith updates only specified fields', () {
      final original = YearConfig(
        year: '2024',
        specialty: 'Original Specialty',
        org: 'Original Org',
        appraiserName: 'Original Appraiser',
        appraiserRole: 'Original Role',
        location: 'Original Location',
      );

      final updated = original.copyWith(
        specialty: 'Updated Specialty',
        org: 'Updated Org',
      );

      expect(updated.year, original.year); // Unchanged
      expect(updated.specialty, 'Updated Specialty'); // Changed
      expect(updated.org, 'Updated Org'); // Changed
      expect(updated.appraiserName, original.appraiserName); // Unchanged
    });

    // TODO: Add tests for repository methods when Firestore mocking is set up:
    // - getProfile
    // - saveProfile
    // - getYearConfig
    // - saveYearConfig
    // - listYears
    // - deleteYear
  });
}






