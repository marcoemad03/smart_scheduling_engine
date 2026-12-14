import 'dart:js_interop';

import 'package:web/web.dart' as web;

Future<bool> showLocalNotification(String title, String body,
    {String? tag}) async {
  try {
    final registrations =
        (await web.window.navigator.serviceWorker.getRegistrations().toDart)
            .toDart;
    web.ServiceWorkerRegistration? push;
    for (final r in registrations) {
      final script = r.active?.scriptURL ?? '';
      if (script.contains('firebase-messaging-sw.js')) push = r;
    }
    push ??= registrations.isEmpty ? null : registrations.first;
    if (push == null) return false;
    await push
        .showNotification(
          title,
          web.NotificationOptions(
            body: body,
            icon: 'icons/Icon-192.png',
            badge: 'icons/badge-96.png',
            dir: 'rtl',
            lang: 'ar',
            tag: tag ?? '',
          ),
        )
        .toDart;
    return true;
  } catch (_) {
    return false;
  }
}
