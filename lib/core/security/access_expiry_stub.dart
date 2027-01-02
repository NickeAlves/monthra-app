import 'package:monthra/core/security/access_expiry.dart';

/// Off the web an expired token is found by its `401`: nothing to keep.
final class PlatformAccessExpiry implements AccessExpiry {
  new();

  @override
  DateTime? get at => null;

  @override
  set at(DateTime? value) {}
}
