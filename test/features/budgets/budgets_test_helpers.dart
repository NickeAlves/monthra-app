import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/auth_fixtures.dart';
import '../../helpers/budget_store.dart';
import '../../helpers/profile_server.dart';
import '../transactions/transactions_test_helpers.dart';

export '../../helpers/budget_store.dart';
export '../transactions/transactions_test_helpers.dart';

/// The app signed in on the budgets page (or [location]), with
/// [demoBudgets] unless [server] says otherwise; the default profile
/// keeps [brightness] (the profile's theme wins once it loads).
Future<ProfileServer> pumpBudgets(
  WidgetTester tester, {
  ProfileServer? server,
  String location = '/budgets',
  Size size = desktop,
  Brightness brightness = Brightness.light,
}) => pumpAccounts(
  tester,
  server:
      server ??
      ProfileServer(
        me: meJson(theme: brightness.name),
        budgets: demoBudgets(),
      ),
  location: location,
  size: size,
  brightness: brightness,
);

extension BudgetsTester on WidgetTester {
  /// Opens the form of the budget of [category] from the list.
  Future<void> openBudget(String category) async {
    final row = find.text(category).first;
    await ensureVisible(row);
    await tap(row);
    await settle();
    expect(find.text(pt.budgetFormEditTitle), findsOneWidget);
  }

  /// Opens the form of a new budget from the page's header.
  Future<void> openNewBudget() async {
    final button = find.text(pt.budgetsNew).first;
    await ensureVisible(button);
    await tap(button);
    await settle();
    expect(find.text(pt.budgetFormCreate), findsOneWidget);
  }
}
