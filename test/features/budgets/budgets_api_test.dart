import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/core/network/api_problem.dart';
import 'package:monthra/features/budgets/data/budgets_api.dart';
import 'package:monthra/features/budgets/data/models/budget.dart';

import '../../helpers/budget_store.dart';
import '../../helpers/fake_api.dart';
import '../../helpers/finance_fixtures.dart';
import '../../helpers/profile_server.dart';

void main() {
  late ProfileServer server;
  late BudgetsApi api;

  setUp(() {
    server = ProfileServer(budgets: demoBudgets());
    api = BudgetsApi(fakeApi(server.adapter).api);
  });

  test("month sends the month and the reader's day", () async {
    final month = await api.month(testMonth, today: testNow);

    final sent = server.adapter.sent.single;
    expect(sent.path, '/api/v1/budgets');
    expect(sent.query, {'month': '2026-11', 'asOf': '2026-11-23'});
    expect(month.projected, isFalse);
    expect(month.budgets.map((b) => (b.categoryId, b.status)), [
      ('cat-groceries', BudgetStatus.ok),
      ('cat-housing', BudgetStatus.ok),
      ('cat-dining', BudgetStatus.warning),
      ('cat-leisure', BudgetStatus.exceeded),
      ('cat-subscriptions', BudgetStatus.ok),
    ]);
    expect(month.totals.map((t) => t.currency), [Currency.brl, Currency.usd]);
    final leisure = month.budgets[3];
    expect(leisure.spent, 12000);
    expect(leisure.remaining, -2000);
  });

  test('a later month is a projection without ids', () async {
    final month = await api.month(testMonth.addMonths(1), today: testNow);

    expect(month.projected, isTrue);
    expect(month.budgets.every((b) => b.isProjected), isTrue);
    // December's rent is still to come; the TV's last installment is dated.
    final housing = month.budgets.firstWhere(
      (b) => b.categoryId == 'cat-housing',
    );
    expect(housing.spent, 0);
    expect(housing.scheduled, 250000);
    expect(
      month.budgets.firstWhere((b) => b.categoryId == 'cat-leisure').spent,
      12000,
    );
  });

  test('create posts the draft; warnAt only when not the default', () async {
    final saved = await api.create(
      const BudgetDraft(
        categoryId: 'cat-health',
        month: testMonth,
        currency: Currency.brl,
        limit: 20000,
      ),
      today: testNow,
    );

    final sent = server.adapter.sent.single;
    expect(sent.method, 'POST');
    expect(sent.query, {'asOf': '2026-11-23'});
    expect(sent.data, {
      'categoryId': 'cat-health',
      'month': '2026-11',
      'currency': 'BRL',
      'limit': 20000,
    });
    // The gym is dated the 28th: it counts already.
    expect(saved.spent, 15990);
    expect(saved.status, BudgetStatus.ok);

    await api.create(
      const BudgetDraft(
        categoryId: 'cat-transport',
        month: YearMonth(2026, 10),
        currency: Currency.eur,
        limit: 100,
        warnAt: 50,
      ),
      today: testNow,
    );
    expect(server.adapter.sent.last.data, containsPair('warnAt', 50));
  });

  test('a second budget for a category is budget_exists', () async {
    await expectLater(
      api.create(
        const BudgetDraft(
          categoryId: 'cat-dining',
          month: testMonth,
          currency: Currency.usd,
          limit: 100,
        ),
        today: testNow,
      ),
      throwsA(
        isA<ApiProblemException>().having(
          (e) => e.code,
          'code',
          ProblemCode.budgetExists,
        ),
      ),
    );
  });

  test('update patches only the changes; delete names the id', () async {
    final saved = await api.update(
      'b-dining',
      const BudgetChanges(limit: 20000),
      today: testNow,
    );
    await api.delete('b-leisure');

    final [patch, delete] = server.adapter.sent;
    expect(patch.method, 'PATCH');
    expect(patch.path, '/api/v1/budgets/b-dining');
    expect(patch.query, {'asOf': '2026-11-23'});
    expect(patch.data, {'limit': 20000});
    expect(saved.status, BudgetStatus.ok);
    expect(delete.method, 'DELETE');
    expect(delete.path, '/api/v1/budgets/b-leisure');
    expect(delete.query, isEmpty);
    expect(
      server.budgets.items.map((b) => b['id']),
      isNot(contains('b-leisure')),
    );
  });
}
