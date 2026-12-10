import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:monthra/core/dates/clock.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/features/budgets/application/budgets_providers.dart';
import 'package:monthra/features/budgets/domain/budgets_view.dart';
import 'package:monthra/features/budgets/presentation/budgets_page.dart';
import 'package:monthra/features/budgets/presentation/widgets/budget_row.dart';
import 'package:monthra/features/categories/application/categories_provider.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// "Budgets at risk": [month]'s budgets near or past their limits, every
/// currency, the highest usage first, [shown] at most (user decision of
/// 2026-12-06). Each opens the budgets page of the month, as "See all"
/// does. It shows nothing while it loads, when its read fails or when no
/// budget is at risk (its [gap] below neither): the dashboard never waits
/// on it.
class BudgetAlertsSection extends ConsumerWidget {
  const new({required this.month, this.gap = 0, super.key});

  final YearMonth month;

  /// The space after the section, when it shows.
  final double gap;

  /// How many budgets show.
  static const int shown = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final current = YearMonth.of(ref.watch(clockProvider)());
    final budgets = ref.watch(budgetMonthProvider(month)).value;
    final categories = ref.watch(categoriesProvider).value;
    if (budgets == null || categories == null) return const SizedBox.shrink();
    final atRisk = BudgetsView.build(
      month: budgets,
      categories: categories,
      current: current,
    ).atRisk;
    if (atRisk.isEmpty) return const SizedBox.shrink();
    final location = BudgetsPage.location(month, current);
    void open() => context.go(location);
    final section = MonthraSection(
      title: Semantics(header: true, child: Text(l10n.dashboardBudgetsTitle)),
      trailing: MonthraTapTarget(
        child: ShadButton.link(
          size: ShadButtonSize.sm,
          onPressed: open,
          child: ButtonLabel(l10n.dashboardBudgetsSeeAll),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final line in atRisk.take(shown))
            BudgetRow(
              key: ValueKey(line.budget.id ?? line.budget.categoryId),
              budget: line.budget,
              category: line.category,
              onPressed: open,
            ),
        ],
      ),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: gap),
      child: section,
    );
  }
}
