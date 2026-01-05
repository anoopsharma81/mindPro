import 'package:hive_flutter/hive_flutter.dart';

/// Service to track onboarding completion status
/// 
/// Stores onboarding completion status locally using Hive.
/// This tracks whether a user has completed the onboarding flow.
class OnboardingService {
  static const String _boxName = 'onboarding';
  static const String _completedKey = 'completed';
  static const String _timestampKey = 'timestamp';
  
  /// Check if user has completed onboarding
  Future<bool> hasCompletedOnboarding() async {
    try {
      final box = await Hive.openBox(_boxName);
      return box.get(_completedKey, defaultValue: false) as bool;
    } catch (e) {
      // If there's an error, assume not completed
      return false;
    }
  }
  
  /// Mark onboarding as complete with timestamp
  Future<void> markOnboardingComplete() async {
    try {
      final box = await Hive.openBox(_boxName);
      await box.put(_completedKey, true);
      await box.put(_timestampKey, DateTime.now().toIso8601String());
    } catch (e) {
      // Log error but don't throw - this is not critical
      print('Error saving onboarding completion: $e');
    }
  }
  
  /// Get when onboarding was completed
  /// 
  /// Returns null if not completed or if timestamp is missing
  Future<DateTime?> getCompletionTimestamp() async {
    try {
      final box = await Hive.openBox(_boxName);
      final timestampStr = box.get(_timestampKey) as String?;
      
      if (timestampStr == null) {
        return null;
      }
      
      return DateTime.parse(timestampStr);
    } catch (e) {
      return null;
    }
  }
  
  /// Reset onboarding status (for testing/debugging)
  Future<void> resetOnboarding() async {
    try {
      final box = await Hive.openBox(_boxName);
      await box.delete(_completedKey);
      await box.delete(_timestampKey);
    } catch (e) {
      print('Error resetting onboarding status: $e');
    }
  }
}
