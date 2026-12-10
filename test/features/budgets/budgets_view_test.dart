import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/features/budgets/data/models/budget.dart';
import 'package:monthra/features/budgets/domain/budgets_view.dart';
import 'package:monthra/features/categories/data/models/category.dart';

import '../../helpers/finance_fixtures.dart';

Budget _budget(
  String category, {
  bool projected = false,
  Currency currency = Currency.brl,
  int limit = 10000,
  int spent = 0,
  BudgetStatus status = BudgetStatus.ok,
}) => Budget(
  id: projected ? null : 'b-$category',
  categoryId: 'cat-$category',
  month: testMonth,
  currency: currency,
  limit: limit,
  warnAt: 80,
  spent: spent,
  scheduled: 0,
  remaining: limit - spent,
  status: status,
);

BudgetMonth _month(List<Budget> budgets, {bool projected = false}) =>
    BudgetMonth(
      month: testMonth,
      projected: projected,
      budgets: budgets,
      totals: [
        for (final currency in {for (final b in budgets) b.currency})
          BudgetTotal(
            currency: currency,
            limit: 1,
            spent: 2,
            scheduled: 3,
            remaining: -1,
          ),
      ],
    );

final List<Category> _categories = [
  for (final c in demoCategories()) Category.fromJson(c),
];

BudgetsView _view(
  BudgetMonth month, {
  YearMonth current = testMonth,
  Currency? preferred,
}) => BudgetsView.build(
  month: month,
  categories: _categories,
  current: current,
  preferred: preferred,
);

void main() {
  test('lines by usage, highest first; ties keep the order', () {
    final view = _view(
      _month([
        _budget('groceries', spent: 4000),
        _budget('dining', spent: 9000, status: BudgetStatus.warning),
        _budget('housing', spent: 4000),
        _budget('leisure', spent: 12000, status: BudgetStatus.exceeded),
      ]),
    );

    expect(view.sections.single.lines.map((l) => l.budget.categoryId), [
      'cat-leisure',
      'cat-dining',
      'cat-groceries',
      'cat-housing',
    ]);
    expect(view.sections.single.lines.first.category?.name, 'Lazer');
    expect(view.atRisk.map((l) => l.budget.categoryId), [
      'cat-leisure',
      'cat-dining',
    ]);
  });

  test('currencies: the preferred first, then alphabetical', () {
    final month = _month([
      _budget('groceries', currency: Currency.usd),
      _budget('dining', currency: Currency.eur),
      _budget('housing'),
    ]);

    expect(_view(month).sections.map((s) => s.currency), [
      Currency.brl,
      Currency.eur,
      Currency.usd,
    ]);
    expect(
      _view(month, preferred: Currency.usd).sections.map((s) => s.currency),
      [Currency.usd, Currency.brl, Currency.eur],
    );
    // The server's totals.
    expect(_view(month).sections.first.total.scheduled, 3);
  });

  test('a total the server left out is added up', () {
    final view = _view(
      BudgetMonth(
        month: testMonth,
        projected: false,
        budgets: [
          _budget('groceries', limit: 1000, spent: 500),
          _budget('dining', limit: 2000, spent: 2500),
        ],
        totals: const [],
      ),
    );

    final total = view.sections.single.total;
    expect((total.limit, total.spent, total.remaining), (3000, 3000, 0));
  });

  test('available: expense categories with no budget, any currency', () {
    final view = _view(
      _month([_budget('groceries'), _budget('dining', currency: Currency.usd)]),
    );

    expect(view.available.map((c) => c.id), [
      'cat-housing',
      'cat-transport',
      'cat-health',
      'cat-leisure',
      'cat-subscriptions',
    ]);
    expect(view.canCreate, isTrue);
  });

  test('an unknown category keeps its budget, with no category', () {
    final view = _view(_month([_budget('gone')]));

    expect(view.sections.single.lines.single.category, isNull);
  });

  test('the kind of month decides the writes', () {
    final empty = _month(const []);
    expect(_view(empty).kind, BudgetMonthKind.current);
    expect(_view(empty).isEmpty, isTrue);
    expect(
      _view(empty, current: testMonth.addMonths(1)).kind,
      BudgetMonthKind.past,
    );

    final projected = _view(
      _month([_budget('groceries', projected: true)], projected: true),
    );
    expect(projected.kind, BudgetMonthKind.projected);
    expect(projected.canCreate, isFalse);
  });

  test('every expense category taken: nothing to create', () {
    final view = _view(
      _month([
        for (final c in _categories)
          if (c.kind == CategoryKind.expense)
            _budget(c.id.substring('cat-'.length)),
      ]),
    );

    expect(view.available, isEmpty);
    expect(view.canCreate, isFalse);
  });
}
