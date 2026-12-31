import 'package:flutter_test/flutter_test.dart';

import '../helpers/auth_fixtures.dart';
import '../helpers/budget_store.dart';
import '../helpers/investment_store.dart';
import '../helpers/profile_server.dart';
import 'transactions/transactions_test_helpers.dart';

/// What a write makes the open pages read again (each write's effects:
/// `data_effects_test.dart`), at once or when they show again: a page
/// behind another one pauses what it watches, not what it listens to (the
/// dashboard's figures).
void main() {
  final pages = [
    pt.navDashboard,
    pt.navTransactions,
    pt.navBudgets,
    pt.navInvestments,
  ];

  Future<ProfileServer> visited(WidgetTester tester) async {
    final server = await pumpAccounts(
      tester,
      server: ProfileServer(
        me: meJson(),
        budgets: demoBudgets(),
        portfolio: demoPortfolio(),
      ),
      location: '/dashboard',
    );
    for (final page in [...pages, pt.navCategories]) {
      await tester.goTo(page);
    }
    server.adapter.sent.clear();
    return server;
  }

  List<String> reads(ProfileServer server) => [
    for (final path in server.adapter.paths)
      if (path.startsWith('GET /api/v1/'))
        path.substring('GET /api/v1/'.length),
  ];

  testWidgets('a renamed category reads the categories, nothing else', (
    tester,
  ) async {
    final server = await visited(tester);
    await tester.tap(find.text('Restaurantes').last);
    await tester.settle();
    await tester.type(pt.categoryFormName, 'Bares');
    await tester.tapLabel(pt.categoryFormSave);
    expect(find.text('Bares'), findsOneWidget);

    for (final page in pages) {
      await tester.goTo(page);
      if (page != pt.navInvestments) {
        expect(find.textContaining('Bares'), findsWidgets, reason: page);
      }
      expect(find.text('Restaurantes'), findsNothing, reason: page);
    }
    expect(reads(server), ['categories']);
  });

  testWidgets('an expense created, changed and deleted reaches the '
      'dashboard and the budgets', (tester) async {
    final server = await visited(tester);

    Future<void> expectReadAgain() async {
      await tester.goTo(pt.navDashboard);
      await tester.goTo(pt.navBudgets);
      expect(
        reads(server),
        containsAll(['dashboard/summary', 'accounts', 'budgets']),
      );
      await tester.goTo(pt.navTransactions);
      server.adapter.sent.clear();
    }

    await tester.goTo(pt.navTransactions);
    server.adapter.sent.clear();
    await tester.openNewTransaction();
    await tester.type(pt.transactionFormAmount, '7000');
    await tester.type(pt.transactionFormDescription, 'Pizza');
    await tester.pick(selectOf(pt.transactionFormCategory), 'Restaurantes');
    await tester.tap(find.text(pt.transactionFormCreate));
    await tester.settle();
    expect(find.text('Pizza'), findsOneWidget);
    await expectReadAgain();

    await tester.openTransaction('Pizza');
    await tester.type(pt.transactionFormAmount, '8000');
    await tester.tap(find.text(pt.transactionFormSave));
    await tester.settle();
    await expectReadAgain();

    await tester.openTransaction('Pizza');
    await tester.tap(find.text(pt.transactionFormDelete));
    await tester.settle();
    await tester.tap(find.text(pt.transactionDeleteConfirm).last);
    await tester.settle();
    expect(find.text('Pizza'), findsNothing);
    await expectReadAgain();
  });
}

extension on WidgetTester {
  /// Opens [page] from the sidebar.
  Future<void> goTo(String page) async {
    await tap(find.text(page).first);
    await settle();
  }
}
