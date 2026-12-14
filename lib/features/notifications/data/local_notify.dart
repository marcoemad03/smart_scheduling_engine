import 'local_notify_stub.dart'
    if (dart.library.js_interop) 'local_notify_web.dart' as impl;

/// Shows a notification on this device straight away, through the push
/// service worker (Android Chrome only allows notifications from there).
/// Returns false when it could not be shown.
///
/// [tag] makes a later notification with the same tag replace this one, so
/// the server's push for the same news does not show twice on this device.
Future<bool> showLocalNotification(String title, String body, {String? tag}) =>
    impl.showLocalNotification(title, body, tag: tag);
