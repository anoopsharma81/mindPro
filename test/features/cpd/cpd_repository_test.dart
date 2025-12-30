import 'package:flutter_test/flutter_test.dart';
import 'package:metanoia_flutter/features/cpd/data/cpd_entry.dart';

void main() {
  group('CpdRepository Tests', () {
    // Note: These tests require mocking Firestore
    // Full implementation would use fake_cloud_firestore or similar

    test('createCpdEntry creates entry with required fields', () {
      final entry = CpdEntry(
        id: 'test-id',
        type: CpdType.course,
        title: 'Test Course',
        hours: 5.0,
        date: DateTime(2024, 1, 15),
        notes: 'Test notes',
        linkedReflectionIds: [],
      );

      expect(entry.id, 'test-id');
      expect(entry.type, CpdType.course);
      expect(entry.title, 'Test Course');
      expect(entry.hours, 5.0);
    });

    test('cpdEntry copyWith updates only specified fields', () {
      final original = CpdEntry(
        id: 'test-id',
        type: CpdType.course,
        title: 'Original Course',
        hours: 5.0,
        date: DateTime(2024, 1, 1),
        linkedReflectionIds: [],
      );

      final updated = original.copyWith(
        title: 'Updated Course',
        hours: 8.0,
      );

      expect(updated.id, original.id); // Unchanged
      expect(updated.title, 'Updated Course'); // Changed
      expect(updated.hours, 8.0); // Changed
      expect(updated.type, original.type); // Unchanged
    });

    test('cpdEntry with autoTags includes domain information', () {
      final autoTags = CpdAutoTags(
        suggestedType: 'course',
        domains: [1, 2],
        impact: 'Enhanced clinical skills',
      );

      final entry = CpdEntry(
        id: 'test-id',
        type: CpdType.course,
        title: 'Test Course',
        hours: 5.0,
        date: DateTime.now(),
        linkedReflectionIds: [],
        autoTags: autoTags,
      );

      expect(entry.hasAutoTags, isTrue);
      expect(entry.domains, [1, 2]);
      expect(entry.autoTags?.impact, 'Enhanced clinical skills');
    });

    test('cpdEntry links to reflection via linkedReflectionIds', () {
      final entry = CpdEntry(
        id: 'test-id',
        type: CpdType.course,
        title: 'Test Course',
        hours: 5.0,
        date: DateTime.now(),
        linkedReflectionIds: ['reflection-1', 'reflection-2'],
      );

      expect(entry.linkedReflectionIds.length, 2);
      expect(entry.linkedReflectionIds, contains('reflection-1'));
      expect(entry.linkedReflectionIds, contains('reflection-2'));
    });

    // TODO: Add tests for repository methods when Firestore mocking is set up:
    // - getAllCpdEntries
    // - getCpdEntry
    // - saveCpdEntry
    // - deleteCpdEntry
    // - filterByType
    // - filterByDomain
    // - getTotalHours
  });
}






