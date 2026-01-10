import 'package:hive_flutter/hive_flutter.dart';

/// Service to manage GDPR disclosure acknowledgment status
/// 
/// Stores disclosure acknowledgment locally using Hive for privacy.
/// This tracks whether a user has seen and acknowledged the GDPR disclosure.
class GdprDisclosureService {
  static const String _boxName = 'gdpr_disclosure';
  static const String _acknowledgedKey = 'acknowledged';
  static const String _timestampKey = 'timestamp';
  static const String _versionKey = 'version';
  
  /// Current version of the GDPR disclosure
  /// Increment this if the disclosure content changes significantly
  static const int currentVersion = 1;
  
  /// Check if user has acknowledged the GDPR disclosure
  Future<bool> hasAcknowledged() async {
    try {
      final box = await Hive.openBox(_boxName);
      final acknowledged = box.get(_acknowledgedKey, defaultValue: false) as bool;
      final version = box.get(_versionKey, defaultValue: 0) as int;
      
      // If version changed, consider it not acknowledged
      if (version != currentVersion) {
        return false;
      }
      
      return acknowledged;
    } catch (e) {
      // If there's an error, assume not acknowledged
      return false;
    }
  }
  
  /// Save GDPR disclosure acknowledgment with timestamp
  /// 
  /// [acknowledged] - Whether the user acknowledged the disclosure
  Future<void> saveAcknowledgment(bool acknowledged) async {
    try {
      final box = await Hive.openBox(_boxName);
      await box.put(_acknowledgedKey, acknowledged);
      await box.put(_timestampKey, DateTime.now().toIso8601String());
      await box.put(_versionKey, currentVersion);
    } catch (e) {
      // Log error but don't throw - this is not critical
      print('Error saving GDPR disclosure acknowledgment: $e');
    }
  }
  
  /// Get when the disclosure was acknowledged
  /// 
  /// Returns null if not acknowledged or if timestamp is missing
  Future<DateTime?> getAcknowledgmentTimestamp() async {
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
  
  /// Get the version of the disclosure that was acknowledged
  Future<int> getAcknowledgedVersion() async {
    try {
      final box = await Hive.openBox(_boxName);
      return box.get(_versionKey, defaultValue: 0) as int;
    } catch (e) {
      return 0;
    }
  }
  
  /// Reset acknowledgment (for testing/debugging)
  Future<void> resetAcknowledgment() async {
    try {
      final box = await Hive.openBox(_boxName);
      await box.delete(_acknowledgedKey);
      await box.delete(_timestampKey);
      await box.delete(_versionKey);
    } catch (e) {
      print('Error resetting GDPR disclosure acknowledgment: $e');
    }
  }
}
