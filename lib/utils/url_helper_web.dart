// This file is only used on web
// It uses dart:html to access window.location directly

import 'dart:html' as html;

/// Get the current browser URL with all query parameters
Uri getCurrentBrowserUri() {
  final location = html.window.location;
  return Uri.parse(location.href);
}
