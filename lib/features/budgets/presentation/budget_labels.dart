import 'package:flutter/widgets.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/format/display_format.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/features/budgets/data/models/budget.dart';
import 'package:monthra/features/budgets/domain/budgets_view.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The color a budget's bar takes: the expense ink while it is fine,
/// amber near its limit, red past it.
Color budgetStatusColor(ShadColorScheme scheme, BudgetStatus status) =>
    switch (status) {
      BudgetStatus.warning => scheme.warning,
      BudgetStatus.exceeded => scheme.destructive,
      BudgetStatus.ok || BudgetStatus.unknown => scheme.expense,
    };

/// What a month's budgets let one change, under the page's title and in
/// the form: the current month carries on, a past one stays, a later one
/// is a projection of [current].
String budgetScopeLine(
  BuildContext context,
  BudgetMonthKind kind, {
  required YearMonth month,
  required YearMonth current,
}) {
  final l10n = context.l10n;
  final format = DisplayFormat.of(context);
  return switch (kind) {
    BudgetMonthKind.current => l10n.budgetsScopeCurrent,
    BudgetMonthKind.past => l10n.budgetsScopePast(format.monthInline(month)),
    BudgetMonthKind.projected => l10n.budgetsScopeProjected(
      format.monthInline(current),
    ),
  };
}

/// "R$ 180,00 restantes · + R$ 120,00 previsto", or how far past the
/// limit it went.
String budgetRemainingLine(
  BuildContext context, {
  required int remaining,
  required int scheduled,
  required Currency currency,
}) {
  final l10n = context.l10n;
  final format = DisplayFormat.of(context);
  String money(int minor) => format.money(minor, currency);
  return [
    if (remaining < 0)
      l10n.budgetsOver(money(-remaining))
    else
      l10n.budgetsRemaining(money(remaining)),
    if (scheduled > 0) l10n.budgetsScheduled(money(scheduled)),
  ].join(' · ');
}

/// "Perto do limite" or "Acima do limite", in the status color with an
/// icon (the color is never the only cue); nothing for a budget that is
/// fine.
class BudgetStatusBadge extends StatelessWidget {
  const new(this.status, {super.key});

  final BudgetStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final (label, icon) = switch (status) {
      BudgetStatus.warning => (
        l10n.budgetStatusWarning,
        LucideIcons.triangleAlert300,
      ),
      BudgetStatus.exceeded => (
        l10n.budgetStatusExceeded,
        LucideIcons.circleAlert300,
      ),
      BudgetStatus.ok || BudgetStatus.unknown => (null, null),
    };
    if (label == null || icon == null) return const SizedBox.shrink();
    final color = budgetStatusColor(theme.colorScheme, status);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: Icon(icon, size: 14, color: color)),
        const SizedBox(width: MonthraSpacing.x1),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.small.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
