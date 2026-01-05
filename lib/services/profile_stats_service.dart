import '../features/reflections/data/reflection.dart';
import '../features/reflections/data/reflection_repository.dart';
import '../features/profile/profile_repository.dart';
import '../core/logger.dart';
import 'firestore_service.dart';
import '../common/storage/storage.dart';

/// Statistics about user's profile activity
class ProfileStats {
  final int totalReflections;
  final Map<int, int> reflectionsByDomain; // domain number -> count
  final double? averageQualityScore;
  final int totalRatedReflections;
  final double? averageUserRating;
  final Map<String, int> reflectionsBySourceType; // source type -> count
  final int reflectionsThisMonth;
  final DateTime? lastActivityDate;
  final int? mostActiveDomain; // domain number
  final int streakDays; // consecutive days with activity
  final int yearsConfigured;

  ProfileStats({
    required this.totalReflections,
    required this.reflectionsByDomain,
    this.averageQualityScore,
    required this.totalRatedReflections,
    this.averageUserRating,
    required this.reflectionsBySourceType,
    required this.reflectionsThisMonth,
    this.lastActivityDate,
    this.mostActiveDomain,
    required this.streakDays,
    required this.yearsConfigured,
  });
}

/// Service for calculating profile statistics
class ProfileStatsService {
  final ProfileRepository _profileRepository;
  final ReflectionRepository Function(String? year) _reflectionRepositoryFactory;

  ProfileStatsService(
    this._profileRepository,
    this._reflectionRepositoryFactory,
  );

  /// Get all reflections across all configured years and years with data
  Future<List<Reflection>> _getAllReflections() async {
    try {
      final allReflections = <Reflection>[];
      final checkedYears = <String>{};
      final firestore = FirestoreService();
      
      Logger.info('Starting to collect all reflections for profile stats...');
      
      // Method 1: Query Firestore directly for all years that have reflections
      // This is more efficient than checking each year individually
      try {
        Logger.info('Querying years collection to find all years with data...');
        final yearsSnapshot = await firestore.queryCollection(
          firestore.yearsCollection,
        );
        
        Logger.info('Found ${yearsSnapshot.docs.length} year documents in Firestore');
        
        for (final yearDoc in yearsSnapshot.docs) {
          final year = yearDoc.id;
          checkedYears.add(year);
          
          try {
            // Query reflections directly from Firestore for this year (without orderBy to avoid index issues)
            final reflectionsSnapshot = await firestore.queryCollection(
              firestore.reflectionsFor(year),
            );
            
            final reflections = reflectionsSnapshot.docs
                .map((doc) {
                  try {
                    final data = doc.data();
                    if (data.isEmpty) return null;
                    return Reflection.fromJson(data);
                  } catch (e, stack) {
                    Logger.error('Failed to parse reflection ${doc.id} from year $year', e, stack);
                    return null;
                  }
                })
                .whereType<Reflection>()
                .toList();
            
            if (reflections.isNotEmpty) {
              allReflections.addAll(reflections);
              Logger.info('Found ${reflections.length} reflections in Firestore for year $year');
            } else {
              Logger.debug('No reflections found for year $year (year doc exists but no reflections)');
            }
          } catch (e, stack) {
            Logger.warning('Failed to query reflections for year $year: $e', e);
          }
        }
      } catch (e, stack) {
        Logger.error('Failed to query years collection: $e', e, stack);
      }

      // Method 2: Also check current year and recent years (even if no year doc exists)
      final currentYear = DateTime.now().year;
      final yearsToCheck = [
        currentYear.toString(),
        (currentYear - 1).toString(),
        (currentYear - 2).toString(),
        (currentYear - 3).toString(),
        (currentYear - 4).toString(),
      ];

      Logger.info('Checking years: ${yearsToCheck.join(", ")}');
      
      for (final year in yearsToCheck) {
        if (checkedYears.contains(year)) {
          Logger.debug('Skipping year $year (already checked)');
          continue; // Already checked
        }
        
        try {
          // Query directly from Firestore
          final reflectionsSnapshot = await firestore.queryCollection(
            firestore.reflectionsFor(year),
          );
          
          Logger.debug('Querying year $year: found ${reflectionsSnapshot.docs.length} documents');
          
          final reflections = reflectionsSnapshot.docs
              .map((doc) {
                try {
                  final data = doc.data();
                  if (data.isEmpty) {
                    Logger.warning('Empty document data for reflection ${doc.id} in year $year');
                    return null;
                  }
                  return Reflection.fromJson(data);
                } catch (e, stack) {
                  Logger.error('Failed to parse reflection ${doc.id} from year $year', e, stack);
                  return null;
                }
              })
              .whereType<Reflection>()
              .toList();
          
          if (reflections.isNotEmpty) {
            allReflections.addAll(reflections);
            Logger.info('Found ${reflections.length} reflections in Firestore for year $year (no year doc)');
          }
        } catch (e, stack) {
          // Log but don't fail - year might not exist
          final errorStr = e.toString().toLowerCase();
          if (errorStr.contains('permission') || errorStr.contains('denied')) {
            Logger.error('Permission denied querying year $year', e, stack);
          } else {
            Logger.debug('No reflections found for year $year (collection may not exist)', e, stack);
          }
        }
      }

      // Method 3: Also try using the reflection repository (which has Hive fallback built in)
      // This catches any reflections that might be in Hive or handled differently
      try {
        Logger.info('Trying reflection repository for current year (includes Hive fallback)...');
        final currentYear = DateTime.now().year.toString();
        final repo = _reflectionRepositoryFactory(currentYear);
        final repoReflections = await repo.list();
        if (repoReflections.isNotEmpty) {
          Logger.info('Repository returned ${repoReflections.length} reflections for current year');
          // Add reflections that aren't already in the list (by ID)
          final existingIds = allReflections.map((r) => r.id).toSet();
          final newRepoReflections = repoReflections.where((r) => !existingIds.contains(r.id)).toList();
          allReflections.addAll(newRepoReflections);
          Logger.info('Added ${newRepoReflections.length} unique reflections from repository');
        }
      } catch (e, stack) {
        Logger.warning('Failed to get reflections from repository: $e');
      }

      // Method 4: Fallback to Hive directly (for old data that might not be in Firestore)
      try {
        Logger.info('Checking Hive directly for legacy reflections...');
        final hiveReflections = await _getHiveReflections();
        if (hiveReflections.isNotEmpty) {
          Logger.info('Found ${hiveReflections.length} reflections in Hive fallback');
          // Add Hive reflections that aren't already in the list (by ID)
          final existingIds = allReflections.map((r) => r.id).toSet();
          final newHiveReflections = hiveReflections.where((r) => !existingIds.contains(r.id)).toList();
          allReflections.addAll(newHiveReflections);
          Logger.info('Added ${newHiveReflections.length} unique reflections from Hive');
        }
      } catch (e, stack) {
        Logger.warning('Failed to check Hive for reflections: $e');
      }

      Logger.info('Total reflections loaded for profile stats: ${allReflections.length}');
      return allReflections;
    } catch (e, stack) {
      Logger.error('Failed to get all reflections for statistics', e, stack);
      return [];
    }
  }

  /// Get reflections from Hive (legacy storage)
  Future<List<Reflection>> _getHiveReflections() async {
    try {
      final map = await KV.getMap('reflections');
      if (map.isEmpty) return [];
      
      return map.values
          .map((v) {
            try {
              return Reflection.fromJson((v as Map).cast<String, dynamic>());
            } catch (e, stack) {
              Logger.error('Failed to parse reflection from Hive', e, stack);
              return null;
            }
          })
          .whereType<Reflection>()
          .toList();
    } catch (e, stack) {
      Logger.debug('Hive storage not available or empty', e, stack);
      return [];
    }
  }

  /// Calculate profile statistics
  Future<ProfileStats> calculateStats() async {
    try {
      final reflections = await _getAllReflections();
      final years = await _profileRepository.listYears();
      final currentYear = DateTime.now().year.toString();
      final allYears = years.contains(currentYear) ? years : [...years, currentYear];

      // Basic counts
      final totalReflections = reflections.length;

      // Reflections by domain
      final reflectionsByDomain = <int, int>{1: 0, 2: 0, 3: 0, 4: 0};
      for (final reflection in reflections) {
        if (reflection.domains != null) {
          for (final domain in reflection.domains!) {
            reflectionsByDomain[domain] = (reflectionsByDomain[domain] ?? 0) + 1;
          }
        }
      }

      // Quality scores
      final scoresWithValues = reflections.where((r) => r.score != null).toList();
      final averageQualityScore = scoresWithValues.isEmpty
          ? null
          : scoresWithValues.map((r) => r.score!).reduce((a, b) => a + b) / scoresWithValues.length;

      // User ratings
      final ratedReflections = reflections.where((r) => r.rating != null).toList();
      final totalRatedReflections = ratedReflections.length;
      final averageUserRating = ratedReflections.isEmpty
          ? null
          : ratedReflections.map((r) => r.rating!).reduce((a, b) => a + b) / ratedReflections.length;

      // Reflections by source type
      final reflectionsBySourceType = <String, int>{};
      for (final reflection in reflections) {
        final sourceType = reflection.sourceType ?? 'manual';
        reflectionsBySourceType[sourceType] = (reflectionsBySourceType[sourceType] ?? 0) + 1;
      }

      // This month's reflections
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final reflectionsThisMonth = reflections
          .where((r) => r.createdAt.isAfter(startOfMonth) || r.createdAt.isAtSameMomentAs(startOfMonth))
          .length;

      // Last activity date
      final lastActivityDate = reflections.isEmpty
          ? null
          : reflections.map((r) => r.createdAt).reduce((a, b) => a.isAfter(b) ? a : b);

      // Most active domain
      int? mostActiveDomain;
      int maxCount = 0;
      reflectionsByDomain.forEach((domain, count) {
        if (count > maxCount) {
          maxCount = count;
          mostActiveDomain = domain;
        }
      });

      // Streak days (consecutive days with activity)
      final streakDays = _calculateStreakDays(reflections);

      return ProfileStats(
        totalReflections: totalReflections,
        reflectionsByDomain: reflectionsByDomain,
        averageQualityScore: averageQualityScore,
        totalRatedReflections: totalRatedReflections,
        averageUserRating: averageUserRating,
        reflectionsBySourceType: reflectionsBySourceType,
        reflectionsThisMonth: reflectionsThisMonth,
        lastActivityDate: lastActivityDate,
        mostActiveDomain: mostActiveDomain,
        streakDays: streakDays,
        yearsConfigured: allYears.length,
      );
    } catch (e, stack) {
      Logger.error('Failed to calculate profile statistics', e, stack);
      // Return empty stats on error
      return ProfileStats(
        totalReflections: 0,
        reflectionsByDomain: {1: 0, 2: 0, 3: 0, 4: 0},
        totalRatedReflections: 0,
        reflectionsBySourceType: {},
        reflectionsThisMonth: 0,
        streakDays: 0,
        yearsConfigured: 0,
      );
    }
  }

  /// Calculate consecutive days with activity
  int _calculateStreakDays(List<Reflection> reflections) {
    if (reflections.isEmpty) return 0;

    // Get unique dates with activity
    final activityDates = reflections
        .map((r) => DateTime(r.createdAt.year, r.createdAt.month, r.createdAt.day))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a)); // Sort descending (most recent first)

    if (activityDates.isEmpty) return 0;

    // Check if most recent activity is today or yesterday
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final yesterdayDate = todayDate.subtract(const Duration(days: 1));

    final mostRecent = activityDates.first;
    if (mostRecent != todayDate && mostRecent != yesterdayDate) {
      // No recent activity, streak is broken
      return 0;
    }

    // Count consecutive days
    int streak = 0;
    DateTime expectedDate = mostRecent == todayDate ? todayDate : yesterdayDate;

    for (final date in activityDates) {
      if (date == expectedDate) {
        streak++;
        expectedDate = expectedDate.subtract(const Duration(days: 1));
      } else if (date.isBefore(expectedDate)) {
        // Gap found, streak broken
        break;
      }
    }

    return streak;
  }
}
