import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/auth_fixtures.dart';
import '../../helpers/investment_store.dart';
import '../../helpers/profile_server.dart';
import '../transactions/transactions_test_helpers.dart';

export '../../helpers/investment_store.dart';
export '../transactions/transactions_test_helpers.dart';

/// The app signed in on the investments page (or [location]), with
/// [demoPortfolio] unless [server] says otherwise.
Future<ProfileServer> pumpInvestments(
  WidgetTester tester, {
  ProfileServer? server,
  String location = '/investments',
  Size size = desktop,
  Brightness brightness = Brightness.light,
}) => pumpAccounts(
  tester,
  server:
      server ??
      ProfileServer(
        me: meJson(theme: brightness.name),
        portfolio: demoPortfolio(),
      ),
  location: location,
  size: size,
  brightness: brightness,
);

extension InvestmentsTester on WidgetTester {
  /// Taps the button that reads [text] (the last one: a form's over the
  /// page's).
  Future<void> tapText(String text) async {
    final finder = find.text(text).last;
    await ensureVisible(finder);
    await tap(finder);
    await settle();
  }

  /// Opens the form of a new movement from an investment's page.
  Future<void> openNewMovement() async {
    await tapText(pt.movementsNew);
    expect(find.text(pt.movementFormCreate), findsOneWidget);
  }
}
