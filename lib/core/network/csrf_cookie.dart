/// The readable half of the double-submit CSRF pair (§6.3), as the server
/// names it (monthra-server `internal/http/cookie`).
library;

import 'package:monthra/core/network/csrf_cookie_stub.dart'
    if (dart.library.js_interop) 'package:monthra/core/network/csrf_cookie_web.dart'
    as impl;

/// The CSRF token this browser holds for the page's origin, or null. Without
/// one it first waits for the request `web/boot.js` may have started: a
/// second one alongside could answer another token, and only the last cookie
/// set would count.
Future<String?> readCsrfCookie() => impl.readCsrfCookie();

/// The CSRF token in [cookies] (a `document.cookie`). Over TLS only the
/// `__Host-` name counts, as on the server: a subdomain can plant the plain
/// one. An unusable value costs a `403 csrf_invalid` and a new token.
String? csrfTokenIn(String cookies, {required bool secure}) {
  final name = secure ? '__Host-monthra_csrf' : 'monthra_csrf';
  for (final cookie in cookies.split(';')) {
    final split = cookie.indexOf('=');
    if (split < 0 || cookie.substring(0, split).trim() != name) continue;
    final value = cookie.substring(split + 1).trim();
    // base64url "." base64url: anything else is not the server's.
    return _token.hasMatch(value) ? value : null;
  }
  return null;
}

final _token = RegExp(r'^[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+$');
