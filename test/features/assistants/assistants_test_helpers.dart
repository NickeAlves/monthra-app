import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/platform/leave_app.dart';
import 'package:monthra/core/security/token_store.dart';
import 'package:monthra/features/auth/data/session_hint.dart';
import 'package:monthra/features/settings/preferences/data/preferences_store.dart';
import 'package:monthra/features/settings/preferences/domain/app_locale.dart';
import 'package:monthra/features/settings/preferences/domain/app_preferences.dart';
import 'package:monthra/features/settings/preferences/domain/theme_preference.dart';

import '../../helpers/app.dart';
import '../../helpers/auth_fixtures.dart';
import '../../helpers/frame.dart';
import '../../helpers/profile_server.dart';
import '../settings/security_test_helpers.dart' show desktop;

/// Opens the app at the address an assistant's request leads to, and
/// records where it sends the browser.
Future<List<String>> pumpConnect(
  WidgetTester tester, {
  required ProfileServer server,
  String fragment = 'request=$testAssistantRequestId',
  bool signedIn = true,
  Size size = desktop,
  Brightness brightness = Brightness.light,
  AppLocale locale = AppLocale.ptBr,
}) async {
  final left = <String>[];
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.reduceMotion();
  await tester.pumpMonthraApp(
    api: server.adapter,
    tokens: MemoryTokenStore(signedIn ? savedTokens : null),
    hint: MemorySessionHint(present: signedIn),
    location: '/connect-assistant#$fragment',
    store: MemoryPreferencesStore(
      AppPreferences(
        locale: locale,
        theme: ThemePreference.fromWire(brightness.name)!,
      ),
    ),
    overrides: [
      leaveAppProvider.overrideWithValue((address) async => left.add(address)),
    ],
  );
  await tester.pumpAndSettle();
  return left;
}
