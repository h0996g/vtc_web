import 'url_launcher_util_stub.dart'
    if (dart.library.html) 'url_launcher_util_web.dart';

/// Opens [url] in a new browser tab. No-op on non-web targets.
void openInNewTab(String url) => openInNewTabImpl(url);
