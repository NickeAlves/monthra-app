import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/data/data_revision.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/forms/form_alert.dart';
import 'package:monthra/features/budgets/presentation/budgets_page.dart';
import 'package:monthra/features/budgets/presentation/widgets/budget_row.dart';

import '../../helpers/app.dart';
import '../../helpers/fake_api.dart';
import '../../helpers/finance_fixtures.dart';
import '../../helpers/profile_server.dart';
import '../../helpers/transaction_store.dart';
import 'budgets_test_helpers.dart';

const String _november = 'novembro de 2026';
const String _october = 'outubro de 2026';

/// The demo budgets' rows go by usage: leisure (120%), dining (87%),
/// housing (83%), groceries (46%); subscriptions in dollars apart.
void main() {
  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text).first).dy;

  group('the month', () {
    testWidgets('lists each currency, the riskiest first', (tester) async {
      await pumpBudgets(tester);

      expect(find.byType(BudgetsPage), findsOneWidget);
      expect(find.text(pt.budgetsScopeCurrent), findsOneWidget);
      expect(find.byType(BudgetRow), findsNWidgets(5));
      expect(find.text(pt.currencyBrl), findsOneWidget);
      expect(find.text(pt.currencyUsd), findsOneWidget);
      expect(
        top(tester, pt.currencyBrl),
        lessThan(top(tester, pt.currencyUsd)),
      );
      // Spent of the limits, over BRL.
      expect(
        findAmount(pt.budgetsSpentOf(brl(320668), brl(425000))),
        findsOneWidget,
      );
      expect(top(tester, 'Lazer'), lessThan(top(tester, 'Restaurantes')));
      expect(top(tester, 'Restaurantes'), lessThan(top(tester, 'Moradia')));
      expect(top(tester, 'Moradia'), lessThan(top(tester, 'Mercado')));
      expect(top(tester, 'Mercado'), lessThan(top(tester, 'Assinaturas')));
      expect(find.text(pt.budgetStatusExceeded), findsOneWidget);
      expect(find.text(pt.budgetStatusWarning), findsOneWidget);
      expect(findAmount(pt.budgetsOver(brl(2000))), findsOneWidget);
      expect(
        findAmount(pt.budgetsSpentOf(brl(12990), brl(15000))),
        findsOneWidget,
      );
      expect(find.text(pt.budgetsNew), findsOneWidget);
      expect(find.text(pt.budgetsAllBudgeted), findsNothing);
    });

    testWidgets('the switcher writes the month in the address', (tester) async {
      await pumpBudgets(tester);

      await tester.tapLabel(pt.dashboardPreviousMonth);
      expect(tester.appLocation.toString(), '/budgets?month=2026-10');
      expect(find.text(pt.budgetsEmptyTitle(_october)), findsOneWidget);
      expect(find.text(pt.budgetsScopePast(_october)), findsOneWidget);

      await tester.tapLabel(pt.dashboardThisMonth);
      expect(tester.appLocation.toString(), '/budgets');
      expect(find.byType(BudgetRow), findsNWidgets(5));
    });

    testWidgets("an alert email's link opens its month", (tester) async {
      final server = await pumpBudgets(
        tester,
        location: '/budgets?month=2026-10',
        server: ProfileServer(
          budgets: [
            ...demoBudgets(),
            budgetJson(
              id: 'b-oct',
              categoryId: 'cat-dining',
              month: '2026-10',
              limit: 15000,
            ),
          ],
        ),
      );

      expect(
        server.adapter.sent
            .where((r) => r.path == '/api/v1/budgets')
            .single
            .query,
        {'month': '2026-10', 'asOf': '2026-11-23'},
      );
      expect(find.text(pt.budgetsScopePast(_october)), findsOneWidget);
      expect(find.byType(BudgetRow), findsOneWidget);
      // A past month takes new budgets too.
      expect(find.text(pt.budgetsNew), findsOneWidget);
    });

    testWidgets('a later month is a projection that only reads', (
      tester,
    ) async {
      await pumpBudgets(tester, location: '/budgets?month=2026-12');

      expect(find.text(pt.budgetsScopeProjected(_november)), findsOneWidget);
      expect(find.byType(BudgetRow), findsNWidgets(5));
      expect(find.text(pt.budgetsNew), findsNothing);
      expect(
        find.descendant(
          of: find.byType(BudgetRow),
          matching: find.byType(TappableRow),
        ),
        findsNothing,
      );
      // December's rent is still to come.
      expect(
        findAmount(
          '${pt.budgetsRemaining(brl(300000))} · '
          '${pt.budgetsScheduled(brl(250000))}',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Moradia'));
      await tester.settle();
      expect(find.text(pt.budgetFormEditTitle), findsNothing);
    });

    testWidgets('a projection with nothing to copy says so', (tester) async {
      await pumpBudgets(
        tester,
        server: ProfileServer(),
        location: '/budgets?month=2026-12',
      );

      expect(find.text(pt.budgetsEmptyProjectedTitle), findsOneWidget);
      expect(
        find.text(pt.budgetsEmptyProjectedMessage(_november)),
        findsOneWidget,
      );
      expect(find.text(pt.budgetFormCreate), findsNothing);
    });

    testWidgets('an empty month offers the first budget', (tester) async {
      await pumpBudgets(tester, server: ProfileServer());

      expect(find.text(pt.budgetsEmptyTitle(_november)), findsOneWidget);
      expect(find.text(pt.budgetsNew), findsNothing);
      await tester.tapLabel(pt.budgetFormCreate);
      expect(find.text(pt.budgetFormCategory), findsOneWidget);
    });

    testWidgets('every expense category budgeted: no new one', (tester) async {
      await pumpBudgets(
        tester,
        server: ProfileServer(
          budgets: [
            for (final c in demoCategories())
              if (c['kind'] == 'expense')
                budgetJson(
                  id: 'b-${c['id']}',
                  categoryId: c['id']! as String,
                  limit: 100000,
                ),
          ],
        ),
      );

      expect(find.text(pt.budgetsAllBudgeted), findsOneWidget);
      expect(find.text(pt.budgetsNew), findsNothing);
    });

    testWidgets('a failed read offers a retry', (tester) async {
      final server = ProfileServer(budgets: demoBudgets())
        ..fail('/api/v1/budgets', Reply.problem(500, 'internal'));
      await pumpBudgets(tester, server: server);

      expect(find.text(pt.budgetsLoadError), findsOneWidget);
      await tester.tapLabel(pt.appRetry);
      expect(find.byType(BudgetRow), findsNWidgets(5));
    });

    testWidgets('an expense recorded elsewhere moves its budget', (
      tester,
    ) async {
      final server = await pumpBudgets(tester);
      expect(find.text(pt.budgetStatusExceeded), findsOneWidget);

      server.transactions.items = [
        ...server.transactions.items,
        transactionJson(
          id: 't-dinner',
          kind: 'expense',
          accountId: 'acc-checking',
          // R$ 189,90 of R$ 150,00: 127%, past the leisure's 120%.
          amount: 6000,
          date: '2026-11-22',
          categoryId: 'cat-dining',
        ),
      ];
      tester.appContainer
          .read(dataRevisionProvider.notifier)
          .bump(DataSet.ledger);
      await tester.settle();

      expect(find.text(pt.budgetStatusExceeded), findsNWidgets(2));
      expect(top(tester, 'Restaurantes'), lessThan(top(tester, 'Lazer')));
    });

    testWidgets('fits a phone, Orçamentos in the bar', (tester) async {
      await pumpBudgets(tester, size: phone);

      expect(tester.takeException(), isNull);
      expect(find.byType(BudgetRow), findsNWidgets(5));
      expect(
        find.descendant(
          of: find.byType(BudgetRow).first,
          matching: find.text(pt.budgetStatusExceeded),
        ),
        findsOneWidget,
      );
    });
  });

  group('the form', () {
    testWidgets('creates a budget for a free category', (tester) async {
      final server = await pumpBudgets(tester);
      await tester.openNewBudget();
      expect(find.text(pt.budgetFormCurrencyHint), findsOneWidget);

      await tester.pick(selectOf(pt.budgetFormCategory), 'Saúde');
      await tester.type(pt.budgetFormLimit, '20000');
      await tester.tapLabel(pt.budgetFormCreate);

      expect(sentTo(server, 'POST', '/api/v1/budgets').single.data, {
        'categoryId': 'cat-health',
        'month': '2026-11',
        'currency': 'BRL',
        'limit': 20000,
      });
      expect(find.text(pt.budgetCreatedToast), findsOneWidget);
      expect(find.text(pt.budgetFormCategory), findsNothing);
      expect(find.byType(BudgetRow), findsNWidgets(6));
      // The gym of the 28th already counts.
      expect(
        findAmount(pt.budgetsSpentOf(brl(15990), brl(20000))),
        findsOneWidget,
      );
    });

    testWidgets('offers only categories without a budget', (tester) async {
      await pumpBudgets(tester);
      await tester.openNewBudget();

      await tester.tap(selectOf(pt.budgetFormCategory));
      await tester.pumpAndSettle();
      expect(find.text('Saúde'), findsOneWidget);
      expect(find.text('Transporte'), findsOneWidget);
      // The page's row stays behind; the list has no second one.
      expect(find.text('Mercado'), findsOneWidget);
      expect(find.text('Salário'), findsNothing);
    });

    testWidgets('asks for the category and the limit', (tester) async {
      final server = await pumpBudgets(tester);
      await tester.openNewBudget();

      await tester.tapLabel(pt.budgetFormCreate);
      expect(find.text(pt.errorFieldRequired), findsNWidgets(2));
      expect(sentTo(server, 'POST', '/api/v1/budgets'), isEmpty);
    });

    testWidgets('a category taken meanwhile: an alert and a new pick', (
      tester,
    ) async {
      final server = await pumpBudgets(tester);
      await tester.openNewBudget();
      await tester.pick(selectOf(pt.budgetFormCategory), 'Saúde');
      await tester.type(pt.budgetFormLimit, '20000');
      server.budgets.items = [
        ...server.budgets.items,
        budgetJson(id: 'b-elsewhere', categoryId: 'cat-health', limit: 100),
      ];

      await tester.tapLabel(pt.budgetFormCreate);

      expect(find.text(pt.budgetExists), findsOneWidget);
      expect(find.byType(FormAlert), findsOneWidget);
      expect(find.text(pt.budgetFormCategoryPlaceholder), findsOneWidget);
      // The page read again behind the form.
      expect(find.byType(BudgetRow), findsNWidgets(6));
    });

    testWidgets("the server's field errors show under the fields", (
      tester,
    ) async {
      final server = await pumpBudgets(tester);
      await tester.openNewBudget();
      await tester.pick(selectOf(pt.budgetFormCategory), 'Saúde');
      await tester.type(pt.budgetFormLimit, '20000');
      server.fail(
        '/api/v1/budgets',
        Reply.problem(
          422,
          'validation_failed',
          errors: [
            {'field': 'limit', 'code': 'out_of_range'},
          ],
        ),
      );

      await tester.tapLabel(pt.budgetFormCreate);

      expect(find.text(pt.errorFieldOutOfRange), findsOneWidget);
      expect(find.byType(FormAlert), findsNothing);
    });

    testWidgets('edits send only what changed', (tester) async {
      final server = await pumpBudgets(tester);
      await tester.openBudget('Restaurantes');

      await tester.type(pt.budgetFormLimit, '20000');
      await tester.tapLabel(pt.budgetFormSave);

      expect(sentTo(server, 'PATCH', '/api/v1/budgets/b-dining').single.data, {
        'limit': 20000,
      });
      expect(find.text(pt.budgetSavedToast), findsOneWidget);
      expect(find.text(pt.budgetStatusWarning), findsNothing);

      await tester.openBudget('Moradia');
      await tester.pick(
        selectOf(pt.budgetFormWarnAt),
        pt.budgetFormWarnAtOption('80%'),
      );
      await tester.tapLabel(pt.budgetFormSave);
      expect(sentTo(server, 'PATCH', '/api/v1/budgets/b-housing').single.data, {
        'warnAt': 80,
      });
      // 83% of the limit is past 80%.
      expect(find.text(pt.budgetStatusWarning), findsOneWidget);
    });

    testWidgets('saving with no change sends nothing', (tester) async {
      final server = await pumpBudgets(tester);
      await tester.openBudget('Mercado');
      await tester.tapLabel(pt.budgetFormSave);

      expect(server.adapter.sent.where((r) => r.method == 'PATCH'), isEmpty);
      expect(find.text(pt.budgetFormEditTitle), findsNothing);
    });

    testWidgets('deletes after asking', (tester) async {
      final server = await pumpBudgets(tester);
      await tester.openBudget('Lazer');

      await tester.tapLabel(pt.budgetFormDelete);
      expect(find.text(pt.budgetDeleteTitle), findsOneWidget);
      expect(find.text(pt.budgetDeleteMessageCurrent), findsOneWidget);
      await tester.tap(find.text(pt.budgetDeleteConfirm).last);
      await tester.settle();

      expect(
        server.adapter.sent.where(
          (r) => r.method == 'DELETE' && r.path == '/api/v1/budgets/b-leisure',
        ),
        hasLength(1),
      );
      expect(find.text(pt.budgetDeletedToast), findsOneWidget);
      expect(find.byType(BudgetRow), findsNWidgets(4));
      expect(find.text(pt.budgetStatusExceeded), findsNothing);
    });

    testWidgets("a past month's delete says it stays there", (tester) async {
      await pumpBudgets(
        tester,
        location: '/budgets?month=2026-10',
        server: ProfileServer(
          budgets: [
            budgetJson(
              id: 'b-oct',
              categoryId: 'cat-dining',
              month: '2026-10',
              limit: 15000,
            ),
          ],
        ),
      );
      await tester.openBudget('Restaurantes');
      expect(find.textContaining(pt.budgetsScopePast(_october)), findsWidgets);

      await tester.tapLabel(pt.budgetFormDelete);
      expect(find.text(pt.budgetDeleteMessagePast(_october)), findsOneWidget);
    });

    testWidgets('a budget deleted elsewhere closes the form', (tester) async {
      final server = await pumpBudgets(tester);
      await tester.openBudget('Restaurantes');
      server.budgets.removeCategory('cat-dining');

      await tester.type(pt.budgetFormLimit, '20000');
      await tester.tapLabel(pt.budgetFormSave);

      expect(find.text(pt.budgetGone), findsOneWidget);
      expect(find.text(pt.budgetFormEditTitle), findsNothing);
      expect(find.byType(BudgetRow), findsNWidgets(4));
    });

    testWidgets("leads to the month's entries of the category", (tester) async {
      await pumpBudgets(tester);
      await tester.openBudget('Restaurantes');

      await tester.tapLabel(pt.budgetSeeTransactions);

      expect(
        tester.appLocation.toString(),
        '/transactions?category=cat-dining',
      );
      expect(find.text(pt.budgetFormEditTitle), findsNothing);
    });
  });
}
