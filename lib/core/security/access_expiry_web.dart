import 'package:monthra/core/security/access_expiry.dart';
import 'package:web/web.dart' as web;

/// The `localStorage` key of the expiry (milliseconds since the epoch).
const String accessExpiryKey = 'monthra.session.expires';

/// The expiry in `localStorage`, shared by the tabs of this origin as the
/// cookies are.
final class PlatformAccessExpiry implements AccessExpiry {
  new();

  @override
  DateTime? get at {
    try {
      final saved = web.window.localStorage.getItem(accessExpiryKey);
      final ms = saved == null ? null : int.tryParse(saved);
      return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
    } on Object {
      // Storage blocked, or a value out of range: unknown.
      return null;
    }
  }

  @override
  set at(DateTime? value) {
    try {
      if (value == null) {
        web.window.localStorage.removeItem(accessExpiryKey);
      } else {
        web.window.localStorage.setItem(
          accessExpiryKey,
          '${value.millisecondsSinceEpoch}',
        );
      }
    } on Object {
      // Storage blocked (private mode, quota): the 401 says it instead.
    }
  }
}
