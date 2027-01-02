import 'dart:async';
import 'dart:js_interop';

import 'package:monthra/core/network/csrf_cookie.dart' show csrfTokenIn;
import 'package:web/web.dart' as web;

/// The `GET /auth/csrf` that `web/boot.js` started, if it did; it never
/// rejects.
@JS('monthraCsrf')
external JSPromise<JSAny?>? get _started;

/// Longer than this and the app asks by itself, with its own timeouts.
const _patience = Duration(seconds: 5);

Future<String?> readCsrfCookie() async {
  final token = _read();
  final started = _started;
  if (token != null || started == null) return token;
  await started.toDart.timeout(_patience, onTimeout: () => null);
  return _read();
}

String? _read() {
  try {
    return csrfTokenIn(
      web.document.cookie,
      secure: web.window.location.protocol == 'https:',
    );
  } on Object {
    // Cookies blocked: the token comes from the API.
    return null;
  }
}
