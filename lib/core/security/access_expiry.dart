/// When the web's access token expires: its cookie is `HttpOnly`, so the app
/// cannot see it. See [AccessExpiry].
library;

import 'package:monthra/core/security/access_expiry_stub.dart'
    if (dart.library.js_interop) 'package:monthra/core/security/access_expiry_web.dart'
    as impl;

/// The moment the access token of this browser expires, by the device's
/// clock, as the last sign-in or refresh told it. With it the client renews
/// an expired session before the first request, instead of sending one that
/// can only answer `401`. It holds no secret and decides nothing: the server
/// checks every token, and a wrong or missing value only costs the `401`.
/// Devices do not keep it.
abstract interface class AccessExpiry {
  /// The expiry of this platform (`localStorage` on the web).
  factory platform() = impl.PlatformAccessExpiry;

  /// Null when unknown.
  DateTime? get at;

  set at(DateTime? value);
}

/// Keeps the expiry in memory (tests).
final class MemoryAccessExpiry implements AccessExpiry {
  new([this.at]);

  @override
  DateTime? at;
}
