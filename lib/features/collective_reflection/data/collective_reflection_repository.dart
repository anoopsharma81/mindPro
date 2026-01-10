import 'package:uuid/uuid.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../common/storage/storage.dart';
import '../../../services/firestore_service.dart';
import '../../../core/logger.dart';
import 'collective_reflection.dart';

const _key = 'collective_reflections';
const _uuid = Uuid();

final collectiveReflectionRepositoryProvider = Provider<CollectiveReflectionRepository>((ref) {
  return CollectiveReflectionRepository();
});

class CollectiveReflectionRepository {
  final FirestoreService _firestore = FirestoreService();
  
  /// List all collective reflections
  Future<List<CollectiveReflection>> list() async {
    try {
      // Try Firestore first
      final snapshot = await _firestore.queryCollection(
        _firestore.collectiveReflectionsFor().orderBy('createdAt', descending: true),
      );
      
      final reflections = snapshot.docs
        .map((doc) {
          try {
            return CollectiveReflection.fromJson(doc.data());
          } catch (e, stack) {
            Logger.error('Failed to parse collective reflection ${doc.id}', e, stack);
            return null;
          }
        })
        .whereType<CollectiveReflection>()
        .toList();
      
      Logger.info('Loaded ${reflections.length} collective reflections from Firestore');
      return reflections;
    } catch (e, stack) {
      Logger.error('Failed to list collective reflections from Firestore, falling back to Hive. Error: $e', e, stack);
      
      // Fallback to Hive
      try {
        final map = await KV.getMap(_key);
        final hiveReflections = map.values
          .map((v) {
            try {
              return CollectiveReflection.fromJson((v as Map).cast<String, dynamic>());
            } catch (e, stack) {
              Logger.error('Failed to parse collective reflection from Hive', e, stack);
              return null;
            }
          })
          .whereType<CollectiveReflection>()
          .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        Logger.info('Loaded ${hiveReflections.length} collective reflections from Hive fallback');
        return hiveReflections;
      } catch (e, stack) {
        Logger.error('Failed to load collective reflections from Hive fallback', e, stack);
        return [];
      }
    }
  }

  /// Get a single collective reflection by ID
  Future<CollectiveReflection?> get(String id) async {
    try {
      // Try Firestore first
      final doc = await _firestore.getDocument(
        _firestore.collectiveReflectionsFor().doc(id),
      );
      
      if (!doc.exists) return null;
      return CollectiveReflection.fromJson(doc.data()!);
    } catch (e, stack) {
      Logger.error('Failed to get collective reflection from Firestore, falling back to Hive', e, stack);
      
      // Fallback to Hive
      final map = await KV.getMap(_key);
      final j = map[id];
      return j == null ? null : CollectiveReflection.fromJson((j as Map).cast<String, dynamic>());
    }
  }

  /// Create a new collective reflection
  Future<CollectiveReflection> create({
    required String title,
    required String content,
    required String dateRange,
    required int reflectionCount,
    List<String> reflectionIds = const [],
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    final cr = CollectiveReflection(
      id: id,
      title: title,
      content: content,
      dateRange: dateRange,
      reflectionCount: reflectionCount,
      createdAt: now,
      updatedAt: now,
      reflectionIds: reflectionIds,
    );
    
    try {
      // Save to Firestore
      final docRef = _firestore.collectiveReflectionsFor().doc(id);
      await _firestore.setDocument(docRef, cr.toJson());
      Logger.info('Collective reflection created in Firestore: $id (path: ${docRef.path})');
      
      // Verify it was saved by reading it back
      final verifyDoc = await _firestore.getDocument(docRef);
      if (!verifyDoc.exists) {
        Logger.warning('Collective reflection $id was not found after save, saving to Hive as backup');
        final map = await KV.getMap(_key);
        map[id] = cr.toJson();
        await KV.setMap(_key, map);
      }
    } catch (e, stack) {
      Logger.error('Failed to create collective reflection in Firestore, saving to Hive. Error: $e', e, stack);
      
      // Fallback to Hive
      try {
        final map = await KV.getMap(_key);
        map[id] = cr.toJson();
        await KV.setMap(_key, map);
        Logger.info('Collective reflection saved to Hive fallback: $id');
      } catch (e2, stack2) {
        Logger.error('Failed to save collective reflection to Hive', e2, stack2);
        rethrow;
      }
    }
    
    return cr;
  }

  /// Update a collective reflection's content
  Future<void> updateContent(String id, String newContent) async {
    try {
      // Update in Firestore
      final docRef = _firestore.collectiveReflectionsFor().doc(id);
      await _firestore.updateDocument(docRef, {
        'content': newContent,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      Logger.info('Collective reflection content updated in Firestore: $id');
      
      // Also update in Hive
      try {
        final map = await KV.getMap(_key);
        final j = map[id];
        if (j != null) {
          final data = (j as Map).cast<String, dynamic>();
          data['content'] = newContent;
          data['updatedAt'] = DateTime.now().toIso8601String();
          map[id] = data;
          await KV.setMap(_key, map);
        }
      } catch (e, stack) {
        Logger.error('Failed to update collective reflection content in Hive', e, stack);
      }
    } catch (e, stack) {
      Logger.error('Failed to update collective reflection content in Firestore', e, stack);
      rethrow;
    }
  }

  /// Update a collective reflection's title
  Future<void> updateTitle(String id, String newTitle) async {
    try {
      // Update in Firestore
      final docRef = _firestore.collectiveReflectionsFor().doc(id);
      await _firestore.updateDocument(docRef, {
        'title': newTitle,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      Logger.info('Collective reflection title updated in Firestore: $id');
      
      // Also update in Hive
      try {
        final map = await KV.getMap(_key);
        final j = map[id];
        if (j != null) {
          final data = (j as Map).cast<String, dynamic>();
          data['title'] = newTitle;
          data['updatedAt'] = DateTime.now().toIso8601String();
          map[id] = data;
          await KV.setMap(_key, map);
        }
      } catch (e, stack) {
        Logger.error('Failed to update collective reflection title in Hive', e, stack);
      }
    } catch (e, stack) {
      Logger.error('Failed to update collective reflection title in Firestore', e, stack);
      rethrow;
    }
  }

  /// Update a collective reflection's content and reflection IDs
  Future<void> updateContentAndReflectionIds(
    String id, 
    String newContent, 
    List<String> newReflectionIds,
    int newReflectionCount,
  ) async {
    try {
      // Update in Firestore
      final docRef = _firestore.collectiveReflectionsFor().doc(id);
      await _firestore.updateDocument(docRef, {
        'content': newContent,
        'reflectionIds': newReflectionIds,
        'reflectionCount': newReflectionCount,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      Logger.info('Collective reflection content and reflection IDs updated in Firestore: $id');
      
      // Also update in Hive
      try {
        final map = await KV.getMap(_key);
        final j = map[id];
        if (j != null) {
          final data = (j as Map).cast<String, dynamic>();
          data['content'] = newContent;
          data['reflectionIds'] = newReflectionIds;
          data['reflectionCount'] = newReflectionCount;
          data['updatedAt'] = DateTime.now().toIso8601String();
          map[id] = data;
          await KV.setMap(_key, map);
        }
      } catch (e, stack) {
        Logger.error('Failed to update collective reflection content and reflection IDs in Hive', e, stack);
      }
    } catch (e, stack) {
      Logger.error('Failed to update collective reflection content and reflection IDs in Firestore', e, stack);
      rethrow;
    }
  }

  /// Delete a collective reflection
  Future<void> delete(String id) async {
    try {
      // Delete from Firestore
      final docRef = _firestore.collectiveReflectionsFor().doc(id);
      await _firestore.deleteDocument(docRef);
      Logger.info('Collective reflection deleted from Firestore: $id');
    } catch (e, stack) {
      Logger.error('Failed to delete collective reflection from Firestore', e, stack);
      rethrow;
    }
    
    // Also delete from Hive
    try {
      final map = await KV.getMap(_key);
      map.remove(id);
      await KV.setMap(_key, map);
    } catch (e, stack) {
      Logger.error('Failed to delete collective reflection from Hive', e, stack);
    }
  }
}






