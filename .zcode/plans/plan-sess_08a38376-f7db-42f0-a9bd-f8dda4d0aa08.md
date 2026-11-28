# Resolve relative `documentUrl` against the API base URL

## Problem

The backend returns `"documentUrl": "uploads/documents/<uuid>.jpg"` — a path relative to the API root. The detail page's `Image.network(doc.documentUrl)` and the "Open original" link (`openInNewTab`) therefore hit a non-existent URL on the admin panel's origin, so previews always fall into the error fallback.

## Fix — resolve once, at parse time (2 files)

**1. `lib/core/constants/api_const.dart`** — add a helper next to `baseUrl` (it owns that knowledge):

```dart
/// Resolves a backend-relative path (e.g. `uploads/documents/a.jpg`) to an
/// absolute URL against [baseUrl]. Absolute URLs pass through unchanged.
static String resolveUrl(String path) {
  if (path.startsWith('http://') || path.startsWith('https://')) {
    return path;
  }
  final base = baseUrl.endsWith('/')
      ? baseUrl.substring(0, baseUrl.length - 1)
      : baseUrl;
  final suffix = path.startsWith('/') ? path.substring(1) : path;
  return '$base/$suffix';
}
```

Guards: absolute `http(s)` URLs (if the backend ever returns a CDN link) pass through unchanged; base/leading slashes are normalized so the join never produces `//`.

**2. `lib/features/document_review/data/models/verification_model.dart`** — apply it where the field is parsed:

```dart
documentUrl: ApiConst.resolveUrl(json['documentUrl'] as String),
```

With this, `doc.documentUrl` is always absolute everywhere it's consumed (preview `Image.network` + `openInNewTab`), with no duplicated logic in widgets. Today that resolves to `http://localhost:3000/uploads/documents/<uuid>.jpg`, and it follows automatically wherever `baseUrl` points (including the production URL when it's switched back).

## Verify

- `flutter analyze` stays clean (the one pre-existing `wilaya_commune_selector` deprecation is untouched).