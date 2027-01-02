import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/app/app.dart';
import 'package:monthra/app/routes.dart';
import 'package:monthra/features/settings/preferences/domain/app_locale.dart';

import '../../helpers/auth_fixtures.dart';
import '../../helpers/golden.dart';
import '../../helpers/profile_server.dart';
import '../settings/security_test_helpers.dart';
import 'assistants_test_helpers.dart';

/// Goldens (motion off) of the page that connects an assistant, in the
/// three languages and with a code asked on a phone, and of the settings
/// with two assistants.
void main() {
  Future<void> compare(WidgetTester tester, String name) async {
    // No cursor in the picture.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    if (!goldensRunHere) {
      markTestSkipped('image comparison runs on Linux only (see README)');
      return;
    }
    await expectLater(
      find.byType(MonthraApp),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  for (final brightness in Brightness.values) {
    for (final (name, size, locale, mfa) in [
      ('connect_desktop', const Size(1280, 900), AppLocale.ptBr, false),
      ('connect_phone', const Size(390, 1000), AppLocale.ptBr, true),
      ('connect_phone_es', const Size(390, 1000), AppLocale.esEs, false),
      ('connect_phone_en', const Size(390, 1000), AppLocale.enUs, false),
    ]) {
      testWidgets('$name ${brightness.name}', tags: ['golden'], (tester) async {
        await pumpConnect(
          tester,
          server: ProfileServer(
            me: meJson(mfa: mfa, theme: brightness.name, locale: locale.tag),
            assistants: [],
          ),
          size: size,
          brightness: brightness,
          locale: locale,
        );
        await compare(tester, '${name}_${brightness.name}');
      });
    }

    testWidgets('settings ${brightness.name}', tags: ['golden'], (
      tester,
    ) async {
      await pumpSignedIn(
        tester,
        location: AppRoutes.settings,
        size: const Size(390, 1000),
        brightness: brightness,
        server: ProfileServer(
          me: meJson(theme: brightness.name),
          assistants: [
            assistantJson(),
            assistantJson(
              id: 'as-gpt',
              name: 'ChatGPT',
              host: 'chatgpt.com',
              paused: true,
              lastUsedAt: null,
            ),
          ],
        ),
      );
      await tester.ensureVisible(find.text('Assistentes'));
      await compare(tester, 'settings_assistants_phone_${brightness.name}');
    });
  }
}
