import 'package:flutter/widgets.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/format/display_format.dart';
import 'package:monthra/features/budgets/data/models/budget.dart';
import 'package:monthra/features/budgets/presentation/budget_labels.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// One budget in a list: its category, what was spent of the limit, its
/// status, the bar (spent, then what is still scheduled, and a tick at
/// the warning share) and what is left. With [onPressed] it is a row that
/// opens something (the form, the budgets page); without (a projected
/// month) it only reads. Its text is read as one node.
class BudgetRow extends StatelessWidget {
  const new({
    required this.budget,
    required this.category,
    this.onPressed,
    super.key,
  });

  final Budget budget;

  /// Null when the category is not in the list.
  final Category? category;
  final VoidCallback? onPressed;

  /// The row's width (at 1x text) under which the figure goes below the
  /// name.
  static const double stackBelow = 340;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final format = DisplayFormat.of(context);
    final caption = theme.textTheme.caption.copyWith(
      color: budget.remaining < 0 ? scheme.destructive : scheme.mutedForeground,
    );
    final figure = Text(
      l10n.budgetsSpentOf(
        format.money(budget.spent, budget.currency),
        format.money(budget.limit, budget.currency),
      ),
      style: theme.textTheme.small.copyWith(
        color: scheme.foreground,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    final onPressed = this.onPressed;
    final content = LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final stacked = constraints.maxWidth < stackBelow * scale;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CategoryIcon(icon: category?.icon ?? 'tag'),
            const SizedBox(width: MonthraSpacing.x3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              category?.name ?? l10n.budgetsCategoryGone,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.label.copyWith(
                                color: scheme.foreground,
                              ),
                            ),
                            BudgetStatusBadge(budget.status),
                            if (stacked) figure,
                          ],
                        ),
                      ),
                      if (!stacked) ...[
                        const SizedBox(width: MonthraSpacing.x3),
                        figure,
                      ],
                    ],
                  ),
                  const SizedBox(height: MonthraSpacing.x2),
                  UsageBar(
                    used: budget.usage,
                    scheduled: budget.scheduledShare,
                    marker: budget.warnAt / 100,
                    color: budgetStatusColor(scheme, budget.status),
                  ),
                  const SizedBox(height: MonthraSpacing.x1),
                  Text(
                    budgetRemainingLine(
                      context,
                      remaining: budget.remaining,
                      scheduled: budget.scheduled,
                      currency: budget.currency,
                    ),
                    style: caption,
                  ),
                ],
              ),
            ),
            if (onPressed != null) ...[
              const SizedBox(width: MonthraSpacing.x2),
              Padding(
                padding: const EdgeInsets.only(top: MonthraSpacing.x1),
                child: ExcludeSemantics(
                  child: Icon(
                    LucideIcons.chevronRight300,
                    size: 16,
                    color: scheme.mutedForeground,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
    if (onPressed != null) {
      return TappableRow(onPressed: onPressed, child: content);
    }
    // The same room as a tappable row's, so both kinds line up.
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: MonthraSpacing.x3,
          vertical: MonthraSpacing.x2,
        ),
        child: content,
      ),
    );
  }
}
