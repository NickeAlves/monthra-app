import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/app/app.dart';
import 'package:monthra/features/accounts/data/models/account.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../helpers/auth_fixtures.dart';
import '../../helpers/finance_fixtures.dart';
import '../../helpers/golden.dart';
import '../../helpers/profile_server.dart';
import 'accounts_test_helpers.dart';

/// What a golden shows on top of the page.
enum _Scene { page, form, pay }

/// The demo accounts with more in the checking account, so its statement
/// opens above zero.
List<Map<String, Object?>> _richer() => [
  for (final a in demoAccounts())
    if (a['id'] == 'acc-checking')
      {...a, 'balance': 1523410, 'projectedBalance': 1523410 - 15990}
    else
      a,
];

/// Goldens (pt-BR, motion off) of the accounts page, a checking account's
/// statement, a card's page (its invoice, entries and months), "Pay
/// invoice" and the form of a new card, on a desktop and a phone, in both
/// themes.
void main() {
  const scenes = [
    ('accounts_desktop', Size(1280, 1000), '/accounts', _Scene.page),
    ('accounts_phone', Size(390, 1300), '/accounts', _Scene.page),
    (
      'account_checking_desktop',
      Size(1280, 1500),
      '/accounts/acc-checking',
      _Scene.page,
    ),
    (
      'account_checking_phone',
      Size(390, 1600),
      '/accounts/acc-checking',
      _Scene.page,
    ),
    (
      'account_card_desktop',
      Size(1280, 1900),
      '/accounts/acc-card',
      _Scene.page,
    ),
    ('account_card_phone', Size(390, 2100), '/accounts/acc-card', _Scene.page),
    (
      'account_pay_invoice_phone',
      Size(390, 1250),
      '/accounts/acc-card',
      _Scene.pay,
    ),
    ('account_form_desktop', Size(1280, 1000), '/accounts', _Scene.form),
    ('account_form_phone', Size(390, 1100), '/accounts', _Scene.form),
  ];

  for (final (name, size, location, scene) in scenes) {
    group(name, () {
      for (final brightness in Brightness.values) {
        testWidgets(brightness.name, tags: ['golden'], (tester) async {
          await pumpAccounts(
            tester,
            server: ProfileServer(
              me: meJson(theme: brightness.name),
              accounts: name.startsWith('account_checking') ? _richer() : null,
            ),
            size: size,
            brightness: brightness,
            location: location,
          );
          if (scene == _Scene.pay) {
            await tester.ensureVisible(find.text(pt.invoicePay));
            await tester.tap(find.text(pt.invoicePay));
            await tester.settle();
            expect(find.text(pt.transactionFormCreate), findsOneWidget);
            // No caret or focus ring blinking in the image.
            FocusManager.instance.primaryFocus?.unfocus();
            await tester.settle();
          }
          if (scene == _Scene.form) {
            await tester.tapLabel(pt.accountsNew);
            await tester.type(pt.accountFormName, 'Cartão Verde');
            await tester.pick(
              find.byType(ShadSelect<AccountType>),
              pt.accountTypeCreditCard,
            );
            await tester.type(pt.accountFormCardDebt, '25000');
            await tester.pick(
              find.byType(ShadSelect<int>).at(0),
              pt.accountFormDay(3),
            );
            await tester.pick(
              find.byType(ShadSelect<int>).at(1),
              pt.accountFormDay(10),
            );
            // The caret blinks: take it away.
            FocusManager.instance.primaryFocus?.unfocus();
            await tester.settle();
          }
          expect(tester.takeException(), isNull);

          if (!goldensRunHere) {
            markTestSkipped('image comparison runs on Linux only (see README)');
            return;
          }
          await expectLater(
            find.byType(MonthraApp),
            matchesGoldenFile('goldens/${name}_${brightness.name}.png'),
          );
        });
      }
    });
  }
}
