import 'package:flutter/foundation.dart' show immutable;
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/features/budgets/data/models/budget.dart';
import 'package:monthra/features/categories/data/models/category.dart';

/// Which writes a month of budgets takes (the server's rules): the
/// reader's month carries changes on to the next months, an earlier one
/// keeps them, a later one is a projection and takes none.
enum BudgetMonthKind { current, past, projected }

/// A budget and its category (null when the category is not in the list).
typedef BudgetLine = ({Budget budget, Category? category});

/// One currency's budgets of a month: the [total] and the [lines].
@immutable
final class BudgetCurrencySection {
  const new({required this.currency, required this.total, required this.lines});

  final Currency currency;
  final BudgetTotal total;
  final List<BudgetLine> lines;
}

/// What the budgets page and the dashboard show of a month (pure): the
/// budgets by currency (the preferred one first, then alphabetical), each
/// currency's lines by usage, highest first, so the ones over and near
/// their limits lead; the expense categories that can still take one.
@immutable
final class BudgetsView {
  const new _({
    required this.month,
    required this.kind,
    required this.sections,
    required this.available,
  });

  factory build({
    required BudgetMonth month,
    required List<Category> categories,
    required YearMonth current,
    Currency? preferred,
  }) {
    final byId = {for (final c in categories) c.id: c};
    final lines = <Currency, List<BudgetLine>>{};
    for (final budget in month.budgets) {
      (lines[budget.currency] ??= []).add((
        budget: budget,
        category: byId[budget.categoryId],
      ));
    }
    final currencies = lines.keys.toList()
      ..sort((a, b) {
        if (a == preferred) return -1;
        if (b == preferred) return 1;
        return a.code.compareTo(b.code);
      });
    final totals = {for (final t in month.totals) t.currency: t};
    final budgeted = {for (final b in month.budgets) b.categoryId};
    return BudgetsView._(
      month: month.month,
      kind: switch (month) {
        BudgetMonth(projected: true) => BudgetMonthKind.projected,
        _ when month.month < current => BudgetMonthKind.past,
        _ => BudgetMonthKind.current,
      },
      sections: [
        for (final currency in currencies)
          BudgetCurrencySection(
            currency: currency,
            total: totals[currency] ?? _sum(currency, lines[currency]!),
            lines: _byUsage(lines[currency]!),
          ),
      ],
      available: [
        for (final c in categories)
          if (c.kind == CategoryKind.expense && !budgeted.contains(c.id)) c,
      ],
    );
  }

  final YearMonth month;
  final BudgetMonthKind kind;
  final List<BudgetCurrencySection> sections;

  /// The expense categories with no budget in [month], in the categories'
  /// order.
  final List<Category> available;

  bool get isEmpty => sections.isEmpty;

  bool get isProjected => kind == BudgetMonthKind.projected;

  /// A new budget fits: the month takes writes and a category is free.
  bool get canCreate => !isProjected && available.isNotEmpty;

  /// The budgets near or past their limits, in every currency, highest
  /// usage first.
  List<BudgetLine> get atRisk => _byUsage([
    for (final section in sections)
      for (final line in section.lines)
        if (line.budget.status.atRisk) line,
  ]);

  static List<BudgetLine> _byUsage(List<BudgetLine> lines) {
    final indexed = lines.indexed.toList()
      ..sort((a, b) {
        final byUsage = b.$2.budget.usage.compareTo(a.$2.budget.usage);
        return byUsage != 0 ? byUsage : a.$1.compareTo(b.$1);
      });
    return [for (final (_, line) in indexed) line];
  }

  static BudgetTotal _sum(Currency currency, List<BudgetLine> lines) {
    var limit = 0;
    var spent = 0;
    var scheduled = 0;
    for (final (:budget, category: _) in lines) {
      limit += budget.limit;
      spent += budget.spent;
      scheduled += budget.scheduled;
    }
    return BudgetTotal(
      currency: currency,
      limit: limit,
      spent: spent,
      scheduled: scheduled,
      remaining: limit - spent,
    );
  }
}
