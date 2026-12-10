import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:monthra/app/routes.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/format/display_format.dart';
import 'package:monthra/core/network/api_error_text.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/features/auth/application/auth_controller.dart';
import 'package:monthra/features/auth/application/auth_state.dart';
import 'package:monthra/features/auth/data/models/me.dart';
import 'package:monthra/features/investments/application/investments_providers.dart';
import 'package:monthra/features/investments/domain/portfolio_view.dart';
import 'package:monthra/features/investments/presentation/investment_form.dart';
import 'package:monthra/features/investments/presentation/investment_labels.dart';
import 'package:monthra/features/investments/presentation/widgets/allocation_bar.dart';
import 'package:monthra/features/investments/presentation/widgets/investment_row.dart';
import 'package:monthra/l10n/currency_names.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The investments page (`/investments`): the portfolio by currency (the
/// preferred one first), each with its value, what was put in, the total
/// return and the split by type, then one section per type (user decision
/// of 2026-12-07). A row opens the investment's page. Values are the
/// server's, rebuilt from the movements on every read; nothing converts
/// between currencies.
class InvestmentsPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final preferred = ref.watch(
      authControllerProvider.select(
        (s) => s is SignedIn ? s.me.preferences.currencyValue : null,
      ),
    );
    final state = ref.watch(portfolioProvider);
    final view = switch (state.value) {
      final p? => PortfolioView.build(p, preferred: preferred),
      null => null,
    };

    void create() => unawaited(showInvestmentForm(context));

    final Widget body;
    if (view != null) {
      body = view.isEmpty
          ? EmptyState(
              icon: LucideIcons.trendingUp300,
              title: l10n.investmentsEmptyTitle,
              message: l10n.investmentsEmptyMessage,
              action: MonthraTapTarget(
                child: ShadButton(
                  onPressed: create,
                  leading: const Icon(LucideIcons.plus300),
                  child: ButtonLabel(l10n.investmentsNew),
                ),
              ),
            )
          : _PortfolioBody(view: view);
    } else if (state.error case final error?) {
      body = ErrorState(
        title: l10n.investmentsLoadError,
        message: error is ApiException ? l10n.apiError(error).message : null,
        onRetry: () => ref.invalidate(portfolioProvider),
        retryLabel: l10n.appRetry,
      );
    } else {
      body = const InvestmentsSkeleton();
    }

    return MonthraPage(
      title: l10n.investmentsTitle,
      description: l10n.investmentsDescription,
      actions: [
        if (view != null && !view.isEmpty && view.canCreate)
          MonthraTapTarget(
            child: ShadButton(
              onPressed: create,
              leading: const Icon(LucideIcons.plus300),
              child: ButtonLabel(l10n.investmentsNew),
            ),
          ),
      ],
      child: body,
    );
  }
}

class _PortfolioBody extends StatelessWidget {
  const new({required this.view});

  final PortfolioView view;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final narrow = context.monthraBreakpoint == MonthraBreakpoint.mobile;
    final gap = narrow ? MonthraSpacing.x6 : MonthraSpacing.x8;
    final several = view.sections.length > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, section) in view.sections.indexed) ...[
          if (i > 0) SizedBox(height: gap),
          _TotalSection(
            section: section,
            title: several ? l10n.currencyName(section.currency) : null,
            first: i == 0,
          ),
          for (final group in section.groups) ...[
            SizedBox(height: gap),
            MonthraSection(
              title: MergeSemantics(
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: MonthraSpacing.x3,
                  runSpacing: MonthraSpacing.x1,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(investmentTypeLabel(l10n, group.type)),
                    ),
                    Text(
                      DisplayFormat.of(context)
                          .money(group.value, section.currency),
                      style: theme.textTheme.small.copyWith(
                        color: theme.colorScheme.foreground,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final investment in group.items)
                    InvestmentRow(
                      key: ValueKey(investment.id),
                      investment: investment,
                      onPressed: () =>
                          context.go(AppRoutes.investment(investment.id)),
                    ),
                ],
              ),
            ),
          ],
        ],
        if (!view.canCreate) ...[
          const SizedBox(height: MonthraSpacing.x4),
          Text(
            l10n.investmentsLimitReached,
            style: theme.textTheme.muted.copyWith(
              color: theme.colorScheme.mutedForeground,
            ),
          ),
        ],
      ],
    );
  }
}

/// A currency's portfolio added up: its value, what was put in, the total
/// return (amount and share) with the payouts received, and the split by
/// type.
class _TotalSection extends StatelessWidget {
  const new({required this.section, required this.title, required this.first});

  final PortfolioCurrencySection section;

  /// The currency's name when there are several; null for one.
  final String? title;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final total = section.total;
    final currency = section.currency;
    final title = this.title;
    final allocation = section.allocation;
    return MonthraSection(
      divider: !first,
      title: title == null ? null : Semantics(header: true, child: Text(title)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: MonthraSpacing.x8,
            runSpacing: MonthraSpacing.x5,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              InvestmentFact(
                label: l10n.investmentsValue,
                child: AmountText(
                  total.value,
                  currency: currency,
                  size: AmountSize.title,
                ),
              ),
              InvestmentFact(
                label: l10n.investmentsContributed,
                child: AmountText(total.contributed, currency: currency),
              ),
              InvestmentFact(
                label: l10n.investmentsReturn,
                child: Text(
                  returnLine(
                    context,
                    amount: total.totalReturn,
                    currency: currency,
                    bps: total.returnBps,
                  ),
                  style: theme.textTheme.p.copyWith(
                    color: gainColor(scheme, total.totalReturn),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              if (total.income > 0)
                InvestmentFact(
                  label: l10n.investmentsIncome,
                  child: AmountText(total.income, currency: currency),
                ),
            ],
          ),
          if (allocation.isNotEmpty) ...[
            const SizedBox(height: MonthraSpacing.x6),
            AllocationBar(parts: allocation),
          ],
        ],
      ),
    );
  }
}

/// A label over its value: the figures of the page and of an investment.
class InvestmentFact extends StatelessWidget {
  const new({required this.label, required this.child, super.key});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: theme.textTheme.small.copyWith(
              color: theme.colorScheme.mutedForeground,
            ),
          ),
          const SizedBox(height: MonthraSpacing.x1),
          child,
        ],
      ),
    );
  }
}

/// The investments page's shape while it loads, read once as "loading".
class InvestmentsSkeleton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: context.l10n.appLoading,
    child: ExcludeSemantics(
      child: MonthraSection(
        divider: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Skeleton(width: 160, height: MonthraSpacing.x6),
                SizedBox(width: MonthraSpacing.x8),
                Skeleton(width: 120),
              ],
            ),
            const SizedBox(height: MonthraSpacing.x6),
            const Skeleton(height: AllocationBar.height),
            for (var i = 0; i < 3; i++) ...[
              const SizedBox(height: MonthraSpacing.x6),
              const Row(
                children: [
                  Skeleton(width: 36, height: 36),
                  SizedBox(width: MonthraSpacing.x3),
                  Expanded(child: Skeleton(height: MonthraSpacing.x3)),
                  SizedBox(width: MonthraSpacing.x8),
                  Skeleton(width: 80, height: MonthraSpacing.x3),
                ],
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
