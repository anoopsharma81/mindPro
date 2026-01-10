import 'package:flutter/foundation.dart' show kIsWeb;

/// Helper to get current URL with query parameters on web
class UrlHelper {
  /// Get the current URL with all query parameters
  /// Works on web by reading from browser location
  static Uri getCurrentUri() {
    if (kIsWeb) {
      // For web, try to get from window location
      // Note: This requires dart:html which we'll use conditionally
      try {
        // Use Uri.base which should include query params on web
        final base = Uri.base;
        // If Uri.base has query params, use it
        if (base.hasQuery) {
          return base;
        }
        // Otherwise, try to parse from window location (requires dart:html)
        // For now, return base and let the route state handle it
        return base;
      } catch (e) {
        return Uri.base;
      }
    } else {
      // For mobile, use Uri.base
      return Uri.base;
    }
  }
  
  /// Get query parameter from current URL
  static String? getQueryParameter(String key) {
    return getCurrentUri().queryParameters[key];
  }
}
