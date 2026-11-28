import 'dart:js_interop';

/// Web implementation: opens [url] in a new browser tab.
///
/// Uses the SDK-bundled `dart:js_interop` (no extra package dependency).
@JS('window.open')
external void _windowOpen(String url, String target);

void openInNewTabImpl(String url) {
  _windowOpen(url, '_blank');
}
