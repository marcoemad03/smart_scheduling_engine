import 'local_notify_stub.dart'
    if (dart.library.js_interop) 'local_notify_web.dart' as impl;

/// Shows a notification on this device straight away, through the push
/// service worker (Android Chrome only allows notifications from there).
/// Returns false when it could not be shown.
Future<bool> showLocalNotification(String title, String body) =>
    impl.showLocalNotification(title, body);
