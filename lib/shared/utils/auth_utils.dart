import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Utility functions for authentication
class AuthUtils {
  /// Check if user signed in with Google
  static bool isGoogleSignIn(User user) {
    for (final providerData in user.providerData) {
      if (providerData.providerId == 'google.com') {
        return true;
      }
    }
    return false;
  }

  /// Get Google photo URL from Firebase Auth user
  /// Returns null if user didn't sign in with Google or has no photo
  static String? getGooglePhotoUrl(User? user) {
    if (user == null) {
      debugPrint('🔍 AuthUtils: User is null');
      return null;
    }
    
    if (!isGoogleSignIn(user)) {
      debugPrint('🔍 AuthUtils: User did not sign in with Google');
      return null;
    }
    
    // Get photo URL from user or providerData
    String? photoUrl = user.photoURL;
    debugPrint('🔍 AuthUtils: user.photoURL = $photoUrl');
    
    // If photoURL is null, try to get it from providerData
    if (photoUrl == null || photoUrl.isEmpty) {
      debugPrint('🔍 AuthUtils: photoURL is null/empty, checking providerData...');
      for (final providerData in user.providerData) {
        debugPrint('🔍 AuthUtils: providerId = ${providerData.providerId}, photoURL = ${providerData.photoURL}');
        if (providerData.providerId == 'google.com' && providerData.photoURL != null) {
          photoUrl = providerData.photoURL;
          debugPrint('🔍 AuthUtils: Found Google photo URL in providerData: $photoUrl');
          break;
        }
      }
    }
    
    // For Google photos, ensure we have the full URL with proper size parameter
    if (photoUrl != null && photoUrl.isNotEmpty) {
      // Google profile pictures can have size parameters - ensure we get a good size
      // If URL doesn't have size parameter, add one for better quality
      if (!photoUrl.contains('=s') && !photoUrl.contains('sz=')) {
        // Add size parameter (s96 = 96x96 pixels, good for avatars)
        final separator = photoUrl.contains('?') ? '&' : '?';
        photoUrl = '$photoUrl${separator}s96-c';
        debugPrint('🔍 AuthUtils: Added size parameter to URL: $photoUrl');
      }
    }
    
    debugPrint('🔍 AuthUtils: Final Google photo URL: $photoUrl');
    return photoUrl;
  }
}
