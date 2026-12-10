import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/features/budgets/data/models/budget.dart';

Map<String, Object?> _json({String? id = 'b-1', String status = 'warning'}) => {
  'id': id,
  'categoryId': 'cat-dining',
  'month': '2026-11',
  'currency': 'BRL',
  'limit': 15000,
  'warnAt': 80,
  'spent': 12990,
  'scheduled': 1500,
  'remaining': 2010,
  'status': status,
  'createdAt': '2026-11-01T12:00:00Z',
  'updatedAt': '2026-11-01T12:00:00Z',
};

void main() {
  test('reads a budget and its shares', () {
    final budget = Budget.fromJson(_json());

    expect(budget.month, const YearMonth(2026, 11));
    expect(budget.currency, Currency.brl);
    expect(budget.status, BudgetStatus.warning);
    expect(budget.status.atRisk, isTrue);
    expect(budget.isProjected, isFalse);
    expect(budget.usage, closeTo(0.866, 1e-3));
    expect(budget.scheduledShare, 0.1);
  });

  test('a projected budget has no id; an unknown status is kept apart', () {
    final budget = Budget.fromJson(_json(id: null, status: 'paused'));

    expect(budget.isProjected, isTrue);
    expect(budget.status, BudgetStatus.unknown);
    expect(budget.status.atRisk, isFalse);
  });

  test('reads a month with its totals', () {
    final month = BudgetMonth.fromJson({
      'month': '2026-12',
      'projected': true,
      'budgets': [_json(id: null)],
      'totals': [
        {
          'currency': 'BRL',
          'limit': 15000,
          'spent': 12990,
          'scheduled': 1500,
          'remaining': 2010,
        },
      ],
    });

    expect(month.projected, isTrue);
    expect(month.budgets.single.isProjected, isTrue);
    expect(month.totals.single.usage, closeTo(0.866, 1e-3));
    expect(BudgetMonth.empty(const YearMonth(2026, 1)).budgets, isEmpty);
  });

  test('a draft sends warnAt only off the default', () {
    const draft = BudgetDraft(
      categoryId: 'c',
      month: YearMonth(2026, 11),
      currency: Currency.usd,
      limit: 100,
    );
    expect(draft.toJson(), {
      'categoryId': 'c',
      'month': '2026-11',
      'currency': 'USD',
      'limit': 100,
    });
    expect(
      const BudgetDraft(
        categoryId: 'c',
        month: YearMonth(2026, 11),
        currency: Currency.usd,
        limit: 100,
        warnAt: 90,
      ).toJson(),
      containsPair('warnAt', 90),
    );
  });

  test('changes send only what differs', () {
    final before = Budget.fromJson(_json());

    expect(
      BudgetChanges.between(before: before, limit: 15000, warnAt: 80).isEmpty,
      isTrue,
    );
    expect(
      BudgetChanges.between(before: before, limit: 20000, warnAt: 80).toJson(),
      {'limit': 20000},
    );
    expect(
      BudgetChanges.between(before: before, limit: 15000, warnAt: 90).toJson(),
      {'warnAt': 90},
    );
  });

  test('the warning choices keep a stored share off the grid', () {
    expect(BudgetLimits.warnAtChoicesWith(80), BudgetLimits.warnAtChoices);
    expect(BudgetLimits.warnAtChoicesWith(33).take(2), [33, 50]);
    expect(BudgetLimits.warnAtChoicesWith(83), contains(83));
    expect(BudgetLimits.warnAtChoicesWith(83).indexOf(83), 7);
  });
}
