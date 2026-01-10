import 'package:uuid/uuid.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../common/storage/storage.dart';
import '../../../services/firestore_service.dart';
import '../../../features/auth/auth_provider.dart';
import '../../../core/logger.dart';
import 'reflection.dart';

const _key = 'reflections';
const _uuid = Uuid();

class ReflectionRepository {
  final FirestoreService _firestore = FirestoreService();
  final String? year;
  
  ReflectionRepository({this.year});
  
  String get _year => year ?? DateTime.now().year.toString();
  
  /// List all reflections for the current year
  Future<List<Reflection>> list() async {
    try {
      Logger.info('Listing reflections for year $_year from Firestore');
      
      // Try Firestore first
      final snapshot = await _firestore.queryCollection(
        _firestore.reflectionsFor(_year).orderBy('createdAt', descending: true),
      );
      
      final reflections = snapshot.docs
        .map((doc) {
          try {
            return Reflection.fromJson(doc.data());
          } catch (e, stack) {
            Logger.error('Failed to parse reflection ${doc.id}', e, stack);
            return null;
          }
        })
        .whereType<Reflection>()
        .toList();
      
      Logger.info('✅ Loaded ${reflections.length} reflections from Firestore for year $_year');
      return reflections;
    } catch (e, stack) {
      final errorStr = e.toString().toLowerCase();
      Logger.warning('Firestore query failed: $errorStr');
      
      // Check if it's a missing index error
      if (errorStr.contains('index') || errorStr.contains('requires an index')) {
        Logger.error(
          'Firestore index missing for reflections query. Please deploy firestore.indexes.json. '
          'Error: $e',
          e,
          stack,
        );
        // Try querying without orderBy as fallback
        try {
          Logger.info('Trying Firestore query without orderBy...');
          final snapshot = await _firestore.queryCollection(
            _firestore.reflectionsFor(_year),
          );
          final reflections = snapshot.docs
            .map((doc) {
              try {
                return Reflection.fromJson(doc.data());
              } catch (e, stack) {
                Logger.error('Failed to parse reflection ${doc.id}', e, stack);
                return null;
              }
            })
            .whereType<Reflection>()
            .toList();
          // Sort in memory
          reflections.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          Logger.info('✅ Loaded ${reflections.length} reflections from Firestore (without orderBy) for year $_year');
          return reflections;
        } catch (e2, stack2) {
          Logger.error('Failed to query Firestore without orderBy, falling back to Hive', e2, stack2);
        }
      } else {
        Logger.error('Failed to list reflections from Firestore. Error: $e', e, stack);
      }
      
      // ⚠️ Only fall back to Hive if Firestore completely fails
      // This is mainly for offline mode or local testing
      Logger.warning('⚠️ Falling back to Hive local storage - this should not happen on production web');
      
      try {
        final map = await KV.getMap(_key);
        final hiveReflections = map.values
          .map((v) {
            try {
              return Reflection.fromJson((v as Map).cast<String, dynamic>());
            } catch (e, stack) {
              Logger.error('Failed to parse reflection from Hive', e, stack);
              return null;
            }
          })
          .whereType<Reflection>()
          .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        Logger.info('Loaded ${hiveReflections.length} reflections from Hive fallback (local storage only)');
        return hiveReflections;
      } catch (e, stack) {
        Logger.error('Failed to load reflections from Hive fallback', e, stack);
        return [];
      }
    }
  }

  /// Get a single reflection by ID
  Future<Reflection?> get(String id) async {
    try {
      // Try Firestore first
      final doc = await _firestore.getDocument(
        _firestore.reflectionsFor(_year).doc(id),
      );
      
      if (!doc.exists) return null;
      return Reflection.fromJson(doc.data()!);
    } catch (e, stack) {
      Logger.error('Failed to get reflection from Firestore, falling back to Hive', e, stack);
      
      // Fallback to Hive
      final map = await KV.getMap(_key);
      final j = map[id];
      return j == null ? null : Reflection.fromJson((j as Map).cast<String, dynamic>());
    }
  }

  /// Create a new reflection
  Future<Reflection> create({
    required String title,
    required String what,
    required String soWhat,
    required String nowWhat,
    List<String> tags = const [],
    List<int>? domains,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    final r = Reflection(
      id: id,
      title: title,
      what: what,
      soWhat: soWhat,
      nowWhat: nowWhat,
      tags: tags,
      createdAt: now,
      updatedAt: now,
      linkedCpdIds: const [],
      domains: domains,
    );
    
    try {
      // Save to Firestore
      final docRef = _firestore.reflectionsFor(_year).doc(id);
      await _firestore.setDocument(docRef, r.toJson());
      Logger.info('Reflection created in Firestore: $id (year: $_year, path: ${docRef.path})');
      
      // Verify it was saved by reading it back
      final verifyDoc = await _firestore.getDocument(docRef);
      if (!verifyDoc.exists) {
        Logger.warning('Reflection $id was not found after save, saving to Hive as backup');
        final map = await KV.getMap(_key);
        map[id] = r.toJson();
        await KV.setMap(_key, map);
      }
    } catch (e, stack) {
      Logger.error('Failed to create reflection in Firestore, saving to Hive. Error: $e', e, stack);
      
      // Fallback to Hive
      try {
        final map = await KV.getMap(_key);
        map[id] = r.toJson();
        await KV.setMap(_key, map);
        Logger.info('Reflection saved to Hive fallback: $id');
      } catch (e2, stack2) {
        Logger.error('Failed to save reflection to Hive fallback', e2, stack2);
        rethrow; // Re-throw if both Firestore and Hive fail
      }
    }
    
    return r;
  }

  /// Save a fully-constructed reflection (useful for AI-extracted reflections)
  Future<Reflection> save(Reflection reflection) async {
    try {
      // Save to Firestore
      final docRef = _firestore.reflectionsFor(_year).doc(reflection.id);
      await _firestore.setDocument(docRef, reflection.toJson());
      Logger.info('Reflection saved in Firestore: ${reflection.id} (year: $_year, path: ${docRef.path})');
      
      // Verify it was saved by reading it back
      final verifyDoc = await _firestore.getDocument(docRef);
      if (!verifyDoc.exists) {
        Logger.warning('Reflection ${reflection.id} was not found after save, saving to Hive as backup');
        final map = await KV.getMap(_key);
        map[reflection.id] = reflection.toJson();
        await KV.setMap(_key, map);
      }
    } catch (e, stack) {
      Logger.error('Failed to save reflection in Firestore, saving to Hive. Error: $e', e, stack);
      
      // Fallback to Hive
      try {
        final map = await KV.getMap(_key);
        map[reflection.id] = reflection.toJson();
        await KV.setMap(_key, map);
        Logger.info('Reflection saved to Hive fallback: ${reflection.id}');
      } catch (e2, stack2) {
        Logger.error('Failed to save reflection to Hive fallback', e2, stack2);
        rethrow; // Re-throw if both Firestore and Hive fail
      }
    }
    
    return reflection;
  }

  /// Update an existing reflection
  Future<Reflection?> update(String id, Reflection patch) async {
    final updated = patch.copyWith(updatedAt: DateTime.now());
    
    try {
      // Update in Firestore
      await _firestore.setDocument(
        _firestore.reflectionsFor(_year).doc(id),
        updated.toJson(),
      );
      Logger.info('Reflection updated in Firestore: $id');
      return updated;
    } catch (e, stack) {
      Logger.error('Failed to update reflection in Firestore, updating Hive', e, stack);
      
      // Fallback to Hive
      final map = await KV.getMap(_key);
      if (!map.containsKey(id)) return null;
      map[id] = updated.toJson();
      await KV.setMap(_key, map);
      return updated;
    }
  }

  /// Delete a reflection
  Future<void> remove(String id) async {
    try {
      // Delete from Firestore
      await _firestore.deleteDocument(
        _firestore.reflectionsFor(_year).doc(id),
      );
      Logger.info('Reflection deleted from Firestore: $id');
    } catch (e, stack) {
      Logger.error('Failed to delete reflection from Firestore, deleting from Hive', e, stack);
      
      // Fallback to Hive
      final map = await KV.getMap(_key);
      map.remove(id);
      await KV.setMap(_key, map);
    }
  }

  /// Search reflections by query
  Future<List<Reflection>> search(String q) async {
    final s = q.trim().toLowerCase();
    final all = await list();
    if (s.isEmpty) return all;
    return all.where((r) =>
      r.title.toLowerCase().contains(s) ||
      r.what.toLowerCase().contains(s) ||
      r.soWhat.toLowerCase().contains(s) ||
      r.nowWhat.toLowerCase().contains(s) ||
      r.tags.any((t) => t.toLowerCase().contains(s))
    ).toList();
  }

  /// Get reflections within a date range
  Future<List<Reflection>> listByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    // Normalize dates to start/end of day in local timezone
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);
    
    try {
      // Get all reflections and filter in memory to avoid Firestore index requirements
      final allReflections = await list();
      
      // Filter by date range
      final filtered = allReflections.where((r) {
        final createdAt = r.createdAt;
        return createdAt.isAfter(start.subtract(const Duration(days: 1))) && 
               createdAt.isBefore(end.add(const Duration(days: 1)));
      }).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      Logger.info('Loaded ${filtered.length} reflections for date range $_year (${start.toIso8601String()} to ${end.toIso8601String()})');
      return filtered;
    } catch (e, stack) {
      Logger.error('Failed to list reflections by date range', e, stack);
      return [];
    }
  }
}

/// Riverpod provider for reflection repository with year scoping
final reflectionRepositoryProvider = Provider<ReflectionRepository>((ref) {
  final year = ref.watch(selectedYearProvider);
  return ReflectionRepository(year: year);
});
