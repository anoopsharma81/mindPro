import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:metanoia_flutter/services/firestore_service.dart';
import 'package:metanoia_flutter/features/reflections/data/reflection.dart';

/// Helper for setting up fake Firestore in tests
class FirestoreTestHelper {
  final FakeFirebaseFirestore _fakeFirestore;
  final String _testUserId;

  FirestoreTestHelper({
    FakeFirebaseFirestore? fakeFirestore,
    String? testUserId,
  })  : _fakeFirestore = fakeFirestore ?? FakeFirebaseFirestore(),
        _testUserId = testUserId ?? 'test-user-123';

  /// Get the fake Firestore instance
  FakeFirebaseFirestore get fakeFirestore => _fakeFirestore;

  /// Get test user ID
  String get testUserId => _testUserId;

  /// Set up test data in fake Firestore
  Future<void> setupTestData({
    Map<String, dynamic>? profile,
    Map<String, Map<String, dynamic>>? reflections,
    Map<String, Map<String, dynamic>>? cpdEntries,
    String year = '2024',
  }) async {
    // Set up profile
    if (profile != null) {
      await _fakeFirestore
          .collection('profiles')
          .doc(_testUserId)
          .set(profile);
    }

    // Set up reflections for the year
    if (reflections != null) {
      final reflectionsRef = _fakeFirestore
          .collection('profiles')
          .doc(_testUserId)
          .collection('years')
          .doc(year)
          .collection('reflections');

      for (final entry in reflections.entries) {
        await reflectionsRef.doc(entry.key).set(entry.value);
      }
    }

    // Set up CPD entries for the year
    if (cpdEntries != null) {
      final cpdRef = _fakeFirestore
          .collection('profiles')
          .doc(_testUserId)
          .collection('years')
          .doc(year)
          .collection('cpd');

      for (final entry in cpdEntries.entries) {
        await cpdRef.doc(entry.key).set(entry.value);
      }
    }
  }

  /// Clear all test data
  Future<void> clearTestData() async {
    // Note: FakeFirebaseFirestore doesn't have a clear method,
    // so we create a new instance. In actual tests, create a new helper.
  }

  /// Get a testable FirestoreService (would require refactoring to inject Firestore)
  /// For now, this is a placeholder showing what would be needed
  FirestoreService createTestableFirestoreService() {
    // NOTE: Current FirestoreService uses FirebaseFirestore.instance directly,
    // which makes it hard to test. For proper testing, FirestoreService should
    // accept FirebaseFirestore as a constructor parameter.
    // 
    // Example refactoring needed:
    // class FirestoreService {
    //   final FirebaseFirestore _firestore;
    //   FirestoreService({FirebaseFirestore? firestore}) 
    //     : _firestore = firestore ?? FirebaseFirestore.instance;
    // }
    //
    // Then we could do:
    // final service = FirestoreService(firestore: _fakeFirestore);
    
    // For now, return the real service (tests would need to use fake_cloud_firestore differently)
    return FirestoreService();
  }
}

/// Helper to create test reflection data in Firestore format
class ReflectionTestData {
  static Map<String, dynamic> toFirestore(Reflection reflection) {
    return {
      'title': reflection.title,
      'what': reflection.what,
      'soWhat': reflection.soWhat,
      'nowWhat': reflection.nowWhat,
      'tags': reflection.tags,
      'createdAt': reflection.createdAt.toIso8601String(),
      'updatedAt': reflection.updatedAt.toIso8601String(),
      'linkedCpdIds': reflection.linkedCpdIds,
      if (reflection.score != null) 'score': reflection.score,
      if (reflection.rating != null) 'rating': reflection.rating,
      if (reflection.domains != null) 'domains': reflection.domains,
      if (reflection.sourceType != null) 'sourceType': reflection.sourceType,
      if (reflection.extractedText != null) 'extractedText': reflection.extractedText,
      if (reflection.sourceUrl != null) 'sourceUrl': reflection.sourceUrl,
      if (reflection.aiConfidence != null) 'aiConfidence': reflection.aiConfidence,
      'isAiGenerated': reflection.isAiGenerated,
      if (reflection.extractedAt != null) 'extractedAt': reflection.extractedAt!.toIso8601String(),
      if (reflection.audioUrl != null) 'audioUrl': reflection.audioUrl,
      if (reflection.audioDurationSeconds != null) 'audioDurationSeconds': reflection.audioDurationSeconds,
      if (reflection.transcriptionText != null) 'transcriptionText': reflection.transcriptionText,
      if (reflection.transcriptionMethod != null) 'transcriptionMethod': reflection.transcriptionMethod,
      if (reflection.transcriptionConfidence != null) 'transcriptionConfidence': reflection.transcriptionConfidence,
      if (reflection.learningLoopId != null) 'learningLoopId': reflection.learningLoopId,
    };
  }

  static Map<String, dynamic> createTestReflection({
    String? id,
    String? title,
    String? what,
    String? soWhat,
    String? nowWhat,
    List<String>? tags,
    List<int>? domains,
    DateTime? createdAt,
  }) {
    final now = createdAt ?? DateTime.now();
    return {
      'title': title ?? 'Test Reflection',
      'what': what ?? 'What happened in this test case',
      'soWhat': soWhat ?? 'Why this was significant',
      'nowWhat': nowWhat ?? 'What will change going forward',
      'tags': tags ?? [],
      'createdAt': now.toIso8601String(),
      'updatedAt': now.toIso8601String(),
      'linkedCpdIds': [],
      if (domains != null) 'domains': domains,
    };
  }
}

/// Helper to create test CPD data in Firestore format
class CpdTestData {
  static Map<String, dynamic> createTestCpd({
    String? id,
    String? type,
    String? title,
    double? hours,
    DateTime? date,
    String? notes,
    List<String>? linkedReflectionIds,
  }) {
    return {
      if (id != null) 'id': id,
      'type': type ?? 'course',
      'title': title ?? 'Test CPD Course',
      'hours': hours ?? 5.0,
      'date': (date ?? DateTime.now()).toIso8601String(),
      'notes': notes ?? '',
      'linkedReflectionIds': linkedReflectionIds ?? [],
    };
  }
}

/// Helper to create test profile data in Firestore format
class ProfileTestData {
  static Map<String, dynamic> createTestProfile({
    String? displayName,
    String? gmcNumber,
    String? defaultYear,
  }) {
    final now = DateTime.now();
    return {
      'displayName': displayName ?? 'Test User',
      'gmcNumber': gmcNumber ?? '12345678',
      'defaultYear': defaultYear ?? DateTime.now().year.toString(),
      'createdAt': now.toIso8601String(),
      'updatedAt': now.toIso8601String(),
    };
  }
}

