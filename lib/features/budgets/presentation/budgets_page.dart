import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:monthra/app/routes.dart';
import 'package:monthra/core/dates/clock.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/format/display_format.dart';
import 'package:monthra/core/network/api_error_text.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/features/auth/application/auth_controller.dart';
import 'package:monthra/features/auth/application/auth_state.dart';
import 'package:monthra/features/auth/data/models/me.dart';
import 'package:monthra/features/budgets/application/budgets_providers.dart';
import 'package:monthra/features/budgets/domain/budgets_view.dart';
import 'package:monthra/features/budgets/presentation/budget_form.dart';
import 'package:monthra/features/budgets/presentation/budget_labels.dart';
import 'package:monthra/features/budgets/presentation/widgets/budget_row.dart';
import 'package:monthra/features/categories/application/categories_provider.dart';
import 'package:monthra/l10n/currency_names.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The budgets page (`/budgets?month=YYYY-MM`, where the alert emails
/// lead): a month's limits per expense category, by currency, each with
/// what the month's expenses took, what is still scheduled and its
/// status, the ones over and near their limits first.
///
/// The current month's changes carry on to the next months, a past
/// month's stay there (user decision of 2026-12-06, the server's rules);
/// a later month is a projection of the current one and only reads. A row
/// opens the form, which also deletes. While another month loads, the
/// last one stays on screen, dimmed.
class BudgetsPage extends ConsumerStatefulWidget {
  const new({this.month, super.key});

  /// The month the address asks for; null for the current one.
  final YearMonth? month;

  /// The month [uri] asks for (`?month=`), null for the current one.
  static YearMonth? monthOf(Uri uri) =>
      YearMonth.tryParse(uri.queryParameters['month']);

  /// The address of [month]'s budgets: `/budgets` for [current].
  static String location(YearMonth month, YearMonth current) => month == current
      ? AppRoutes.budgets
      : Uri(
          path: AppRoutes.budgets,
          queryParameters: {'month': month.toString()},
        ).toString();

  @override
  ConsumerState<BudgetsPage> createState() => _BudgetsPageState();
}

class _BudgetsPageState extends ConsumerState<BudgetsPage> {
  /// What showed last, kept on screen (dimmed) while another month loads.
  BudgetsView? _shown;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = YearMonth.of(ref.watch(clockProvider)());
    final month = widget.month ?? current;
    final preferred = ref.watch(
      authControllerProvider.select(
        (s) => s is SignedIn ? s.me.preferences.currencyValue : null,
      ),
    );
    final budgets = ref.watch(budgetMonthProvider(month));
    final categories = ref.watch(categoriesProvider);
    final view = switch ((budgets.value, categories.value)) {
      (final m?, final c?) => BudgetsView.build(
        month: m,
        categories: c,
        current: current,
        preferred: preferred,
      ),
      _ => null,
    };
    if (view != null) _shown = view;
    final loading = budgets.isLoading || categories.isLoading;
    final shown = view ?? (loading ? _shown : null);
    final waiting = view == null;

    void create(BudgetsView view) =>
        unawaited(showBudgetForm(context, month: view.month, current: current));

    final Widget body;
    if (shown != null) {
      body = Semantics(
        container: true,
        label: waiting ? l10n.budgetsLoading : null,
        liveRegion: waiting,
        child: ExcludeSemantics(
          excluding: waiting,
          child: IgnorePointer(
            ignoring: waiting,
            child: AnimatedOpacity(
              opacity: waiting ? 0.5 : 1,
              duration: MonthraMotion.of(context, MonthraMotion.fast),
              curve: MonthraMotion.curve,
              child: _BudgetsBody(
                view: shown,
                current: current,
                onCreate: () => create(shown),
              ),
            ),
          ),
        ),
      );
    } else if (budgets.error ?? categories.error case final error?) {
      body = ErrorState(
        title: l10n.budgetsLoadError,
        message: error is ApiException ? l10n.apiError(error).message : null,
        onRetry: () => ref
          ..invalidate(budgetMonthProvider(month))
          ..invalidate(categoriesProvider),
        retryLabel: l10n.appRetry,
      );
    } else {
      body = const BudgetsSkeleton();
    }

    return MonthraPage(
      title: l10n.budgetsTitle,
      description: l10n.budgetsDescription,
      actions: [
        MonthSwitcher(
          month: month,
          current: current,
          onChanged: (next) => context.go(BudgetsPage.location(next, current)),
          labels: (
            previous: l10n.dashboardPreviousMonth,
            next: l10n.dashboardNextMonth,
            current: l10n.dashboardThisMonth,
          ),
        ),
        if (view != null && view.canCreate && !view.isEmpty)
          MonthraTapTarget(
            child: ShadButton(
              onPressed: () => create(view),
              leading: const Icon(LucideIcons.plus300),
              child: ButtonLabel(l10n.budgetsNew),
            ),
          ),
      ],
      child: body,
    );
  }
}

/// A month's budgets: what its changes reach, then each currency's total
/// and budgets; the empty states.
class _BudgetsBody extends StatelessWidget {
  const new({
    required this.view,
    required this.current,
    required this.onCreate,
  });

  final BudgetsView view;
  final YearMonth current;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final format = DisplayFormat.of(context);
    final muted = theme.textTheme.muted.copyWith(
      color: theme.colorScheme.mutedForeground,
    );
    final narrow = context.monthraBreakpoint == MonthraBreakpoint.mobile;
    final gap = narrow ? MonthraSpacing.x6 : MonthraSpacing.x8;
    final scope = _ScopeLine(
      icon: view.isProjected
          ? LucideIcons.calendarClock300
          : LucideIcons.info300,
      text: budgetScopeLine(
        context,
        view.kind,
        month: view.month,
        current: current,
      ),
    );
    if (view.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          scope,
          SizedBox(height: gap),
          if (view.isProjected)
            EmptyState(
              icon: LucideIcons.piggyBank300,
              title: l10n.budgetsEmptyProjectedTitle,
              message: l10n.budgetsEmptyProjectedMessage(
                format.monthInline(current),
              ),
            )
          else
            EmptyState(
              icon: LucideIcons.piggyBank300,
              title: l10n.budgetsEmptyTitle(format.monthInline(view.month)),
              message: l10n.budgetsEmptyMessage,
              action: view.canCreate
                  ? MonthraTapTarget(
                      child: ShadButton(
                        onPressed: onCreate,
                        leading: const Icon(LucideIcons.plus300),
                        child: ButtonLabel(l10n.budgetFormCreate),
                      ),
                    )
                  : null,
            ),
        ],
      );
    }
    final several = view.sections.length > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        scope,
        const SizedBox(height: MonthraSpacing.x2),
        for (final (i, section) in view.sections.indexed) ...[
          if (i > 0) SizedBox(height: gap),
          _CurrencySection(
            section: section,
            title: several
                ? l10n.currencyName(section.currency)
                : l10n.budgetsTotal,
            onOpen: view.isProjected
                ? null
                : (line) => unawaited(
                    showBudgetForm(
                      context,
                      month: view.month,
                      current: current,
                      budget: line.budget,
                      category: line.category,
                    ),
                  ),
          ),
        ],
        if (!view.isProjected && view.available.isEmpty) ...[
          const SizedBox(height: MonthraSpacing.x4),
          Text(l10n.budgetsAllBudgeted, style: muted),
        ],
      ],
    );
  }
}

/// What a month's changes reach, as a muted line with an icon.
class _ScopeLine extends StatelessWidget {
  const new({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final color = theme.colorScheme.mutedForeground;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: ExcludeSemantics(child: Icon(icon, size: 16, color: color)),
        ),
        const SizedBox(width: MonthraSpacing.x2),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.muted.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// One currency's budgets: the total spent of the limits with its bar
/// and what is left, then each budget.
class _CurrencySection extends StatelessWidget {
  const new({required this.section, required this.title, required this.onOpen});

  final BudgetCurrencySection section;
  final String title;

  /// Opens a budget; null in a projected month.
  final ValueChanged<BudgetLine>? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final format = DisplayFormat.of(context);
    final total = section.total;
    final over = total.remaining < 0;
    final onOpen = this.onOpen;
    return MonthraSection(
      // The figure goes under the title when both do not fit a line.
      title: MergeSemantics(
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: MonthraSpacing.x3,
          runSpacing: MonthraSpacing.x1,
          children: [
            Text(title),
            Text(
              l10n.budgetsSpentOf(
                format.money(total.spent, section.currency),
                format.money(total.limit, section.currency),
              ),
              style: theme.textTheme.small.copyWith(
                color: scheme.foreground,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UsageBar(
            used: total.usage,
            scheduled: total.scheduledShare,
            color: over ? scheme.destructive : scheme.expense,
          ),
          const SizedBox(height: MonthraSpacing.x1),
          Text(
            budgetRemainingLine(
              context,
              remaining: total.remaining,
              scheduled: total.scheduled,
              currency: section.currency,
            ),
            style: theme.textTheme.caption.copyWith(
              color: over ? scheme.destructive : scheme.mutedForeground,
            ),
          ),
          const SizedBox(height: MonthraSpacing.x4),
          for (final line in section.lines)
            BudgetRow(
              key: ValueKey(line.budget.id ?? line.budget.categoryId),
              budget: line.budget,
              category: line.category,
              onPressed: onOpen == null ? null : () => onOpen(line),
            ),
        ],
      ),
    );
  }
}

/// The budgets page's shape while it loads, read once as "loading".
class BudgetsSkeleton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: context.l10n.budgetsLoading,
    child: ExcludeSemantics(
      child: MonthraSection(
        divider: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Skeleton(width: 240),
            const SizedBox(height: MonthraSpacing.x6),
            const Skeleton(height: UsageBar.height),
            for (var i = 0; i < 3; i++) ...[
              const SizedBox(height: MonthraSpacing.x6),
              const Row(
                children: [
                  Skeleton(width: 36, height: 36),
                  SizedBox(width: MonthraSpacing.x3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Skeleton(width: 140, height: MonthraSpacing.x3),
                        SizedBox(height: MonthraSpacing.x3),
                        Skeleton(height: UsageBar.height),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
