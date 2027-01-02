import 'package:monthra/core/platform/leave_app_io.dart'
    if (dart.library.js_interop) 'package:monthra/core/platform/leave_app_web.dart'
    as impl;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'leave_app.g.dart';

/// Sends the person to an address outside the app. In a browser this page
/// gives its place to it in the history (an earlier entry may still lead
/// here, such as a sign-in on the way); on a device it opens in the browser.
@Riverpod(keepAlive: true)
Future<void> Function(String address) leaveApp(Ref ref) => impl.leaveApp;
