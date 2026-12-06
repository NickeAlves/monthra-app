import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:monthra/app/routes.dart';
import 'package:monthra/core/dates/clock.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/format/display_format.dart';
import 'package:monthra/core/forms/form_alert.dart';
import 'package:monthra/core/network/api_error_text.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/features/accounts/application/accounts_provider.dart';
import 'package:monthra/features/accounts/data/models/account.dart';
import 'package:monthra/features/accounts/presentation/account_form.dart';
import 'package:monthra/features/auth/application/auth_controller.dart';
import 'package:monthra/features/auth/application/auth_state.dart';
import 'package:monthra/features/auth/data/models/me.dart';
import 'package:monthra/features/categories/application/categories_provider.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/features/recurrences/application/recurrences_providers.dart';
import 'package:monthra/features/recurrences/data/models/recurrence.dart';
import 'package:monthra/features/recurrences/domain/recurrences_view.dart';
import 'package:monthra/features/recurrences/presentation/widgets/recurrence_rows.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';
import 'package:monthra/features/transactions/presentation/transaction_form.dart';
import 'package:monthra/features/transactions/presentation/transaction_labels.dart';
import 'package:monthra/features/transactions/presentation/widgets/transaction_day_list.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The lookups a recurrence row names: accounts and categories by id.
typedef _Lookups = ({
  Map<String, Account> accounts,
  Map<String, Category> categories,
});

/// The recurrences page (`/recurrences`): what the active ones add up to
/// in an average month (per currency), the occurrences of the next
/// [upcomingDays] days, then the active recurrences by kind (each sorted
/// by its next day) and the ended ones last. A row opens the recurrence's
/// page; "New recurring" opens the transaction form with "Repeat" on (off
/// at the server's cap).
class RecurrencesPage extends ConsumerStatefulWidget {
  const new({super.key});

  /// How far ahead the page lists occurrences.
  static const int upcomingDays = 30;

  /// The upcoming occurrences shown before "Show all".
  static const int upcomingShown = 10;

  @override
  ConsumerState<RecurrencesPage> createState() => _RecurrencesPageState();
}

class _RecurrencesPageState extends ConsumerState<RecurrencesPage> {
  bool _showAll = false;

  void _create() => unawaited(
    showTransactionForm(context, preset: const TransactionPreset(repeat: true)),
  );

  void _open(String id) => context.go(AppRoutes.recurrence(id));

  void _retry() {
    ref
      ..invalidate(recurrencesProvider)
      ..invalidate(accountsProvider)
      ..invalidate(categoriesProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final preferred = ref.watch(
      authControllerProvider.select(
        (s) => s is SignedIn ? s.me.preferences.currencyValue : null,
      ),
    );
    final recurrences = ref.watch(recurrencesProvider);
    final accounts = ref.watch(accountsProvider);
    final categories = ref.watch(categoriesProvider);
    final view = switch (recurrences.value) {
      final list? => RecurrencesView.build(list, preferred: preferred),
      null => null,
    };
    final lookups = switch ((accounts.value, categories.value)) {
      (final a?, final c?) => (
        accounts: {for (final x in a) x.id: x},
        categories: {for (final x in c) x.id: x},
      ),
      _ => null,
    };

    final Widget body;
    final noAccounts = accounts.value?.isEmpty ?? false;
    if (view != null && view.isEmpty && noAccounts) {
      body = EmptyState(
        icon: LucideIcons.wallet300,
        title: l10n.transactionsNoAccountsTitle,
        message: l10n.transactionsNoAccountsMessage,
        action: MonthraTapTarget(
          child: ShadButton(
            onPressed: () => unawaited(showAccountForm(context)),
            leading: const Icon(LucideIcons.plus300),
            child: ButtonLabel(l10n.accountsCreateFirst),
          ),
        ),
      );
    } else if (view != null && view.isEmpty) {
      body = EmptyState(
        icon: LucideIcons.repeat300,
        title: l10n.recurrencesEmptyTitle,
        message: l10n.recurrencesEmptyMessage,
        action: MonthraTapTarget(
          child: ShadButton(
            onPressed: _create,
            leading: const Icon(LucideIcons.plus300),
            child: ButtonLabel(l10n.recurrencesNew),
          ),
        ),
      );
    } else if ((view, lookups) case (final v?, final l?)) {
      body = _content(v, l);
    } else if (recurrences.error ?? accounts.error ?? categories.error
        case final error?) {
      body = ErrorState(
        title: l10n.recurrencesLoadError,
        message: error is ApiException ? l10n.apiError(error).message : null,
        onRetry: _retry,
        retryLabel: l10n.appRetry,
      );
    } else {
      body = TransactionListSkeleton(label: l10n.appLoading, days: 3);
    }

    return MonthraPage(
      title: l10n.recurrencesTitle,
      description: l10n.recurrencesDescription,
      actions: [
        if (view != null && !view.isEmpty)
          MonthraTapTarget(
            child: ShadButton(
              enabled: view.canCreate,
              onPressed: _create,
              leading: const Icon(LucideIcons.plus300),
              child: ButtonLabel(l10n.recurrencesNew),
            ),
          ),
      ],
      child: body,
    );
  }

  Widget _content(RecurrencesView view, _Lookups lookups) {
    final l10n = context.l10n;
    final narrow = context.monthraBreakpoint == MonthraBreakpoint.mobile;
    final gap = narrow ? MonthraSpacing.x6 : MonthraSpacing.x8;
    final today = ref.watch(clockProvider)();
    // The page's first block sits right under its title: no line above.
    var first = true;
    bool divider() {
      final line = !first;
      first = false;
      return line;
    }

    Widget section(String title, List<Recurrence> list) => MonthraSection(
      divider: divider(),
      title: Semantics(header: true, child: Text(title)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final r in list)
            RecurrenceRow(
              key: ValueKey(r.id),
              recurrence: r,
              accounts: lookups.accounts,
              categories: lookups.categories,
              today: today,
              onPressed: () => _open(r.id),
            ),
        ],
      ),
    );

    final kinds = [
      (TransactionKind.expense, view.expense),
      (TransactionKind.income, view.income),
      (TransactionKind.transfer, view.transfer),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!view.canCreate) ...[
          FormAlert(
            message: l10n.recurrencesLimitReached(
              RecurrenceLimits.maxRecurrences,
            ),
          ),
          SizedBox(height: gap),
        ],
        if (view.totals.isNotEmpty) ...[
          _Totals(totals: view.totals, divider: divider()),
          SizedBox(height: gap),
        ],
        _Upcoming(
          lookups: lookups,
          divider: divider(),
          showAll: _showAll,
          onShowAll: () => setState(() => _showAll = true),
          onOpen: _open,
        ),
        for (final (kind, list) in kinds)
          if (list.isNotEmpty) ...[
            SizedBox(height: gap),
            section(l10n.recurrencesSection(kind.name), list),
          ],
        if (view.ended.isNotEmpty) ...[
          SizedBox(height: gap),
          section(l10n.recurrencesEndedSection, view.ended),
        ],
      ],
    );
  }
}

/// What the active recurring expenses and income come to in an average
/// month, one line per currency.
class _Totals extends StatelessWidget {
  const new({required this.totals, required this.divider});

  final List<RecurringTotals> totals;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final format = DisplayFormat.of(context);
    Widget figure(String label, int minor, RecurringTotals total) {
      final money = format.money(minor, total.currency);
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
            Semantics(
              label: l10n.recurrencesPerMonthSemantics(money),
              child: ExcludeSemantics(
                child: Text(
                  l10n.recurrencesPerMonth(money),
                  style: theme.textTheme.amountTitle,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return MonthraSection(
      divider: divider,
      description: Text(l10n.recurrencesTotalsHint),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, total) in totals.indexed) ...[
            if (i > 0) const SizedBox(height: MonthraSpacing.x4),
            Wrap(
              spacing: MonthraSpacing.x8,
              runSpacing: MonthraSpacing.x3,
              children: [
                if (total.expense > 0)
                  figure(l10n.recurrencesTotalsExpense, total.expense, total),
                if (total.income > 0)
                  figure(l10n.recurrencesTotalsIncome, total.income, total),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// The occurrences of the next days, by day: the first
/// [RecurrencesPage.upcomingShown], then "Show all".
class _Upcoming extends ConsumerWidget {
  const new({
    required this.lookups,
    required this.divider,
    required this.showAll,
    required this.onShowAll,
    required this.onOpen,
  });

  final _Lookups lookups;
  final bool divider;
  final bool showAll;
  final VoidCallback onShowAll;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    const days = RecurrencesPage.upcomingDays;
    final state = ref.watch(upcomingOccurrencesProvider(days));
    final today = ref.watch(clockProvider)();
    final Widget body;
    if (state.value case final all?) {
      if (all.isEmpty) {
        body = Text(
          l10n.recurrencesUpcomingEmpty(days),
          style: theme.textTheme.muted.copyWith(
            color: theme.colorScheme.mutedForeground,
          ),
        );
      } else {
        final shown = showAll
            ? all
            : all.take(RecurrencesPage.upcomingShown).toList();
        final byDay = <DateTime, List<UpcomingOccurrence>>{};
        for (final o in shown) {
          (byDay[DateTime(o.date.year, o.date.month, o.date.day)] ??= []).add(
            o,
          );
        }
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, MapEntry(key: day, value: list))
                in byDay.entries.indexed) ...[
              Padding(
                padding: EdgeInsets.only(
                  top: i == 0 ? 0 : MonthraSpacing.x4,
                  bottom: MonthraSpacing.x1,
                ),
                child: Semantics(
                  header: true,
                  child: Text(
                    dayHeading(context, day, today),
                    style: theme.textTheme.small.copyWith(
                      color: theme.colorScheme.mutedForeground,
                    ),
                  ),
                ),
              ),
              for (final o in list)
                UpcomingRow(
                  occurrence: o,
                  accounts: lookups.accounts,
                  categories: lookups.categories,
                  onPressed: () => onOpen(o.recurrenceId),
                ),
            ],
            if (shown.length < all.length) ...[
              const SizedBox(height: MonthraSpacing.x3),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: MonthraTapTarget(
                  child: ShadButton.outline(
                    onPressed: onShowAll,
                    child: ButtonLabel(
                      l10n.recurrencesUpcomingShowAll(all.length),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      }
    } else if (state.error case final error?) {
      body = ErrorState(
        title: l10n.recurrencesLoadError,
        message: error is ApiException ? l10n.apiError(error).message : null,
        onRetry: () => ref.invalidate(upcomingOccurrencesProvider(days)),
        retryLabel: l10n.appRetry,
      );
    } else {
      body = TransactionListSkeleton(label: l10n.appLoading, days: 1);
    }
    return MonthraSection(
      divider: divider,
      title: Semantics(
        header: true,
        child: Text(l10n.recurrencesUpcomingTitle(days)),
      ),
      child: body,
    );
  }
}
