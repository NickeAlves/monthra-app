import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:monthra/core/dates/clock.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/format/display_format.dart';
import 'package:monthra/core/network/api_error_text.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/features/accounts/application/accounts_provider.dart';
import 'package:monthra/features/accounts/data/models/account.dart';
import 'package:monthra/features/categories/application/categories_provider.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/features/recurrences/application/recurrences_providers.dart';
import 'package:monthra/features/transactions/application/transactions_providers.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';
import 'package:monthra/features/transactions/domain/transaction_rules.dart';
import 'package:monthra/features/transactions/domain/transactions_query.dart';
import 'package:monthra/features/transactions/presentation/transaction_form.dart';
import 'package:monthra/features/transactions/presentation/widgets/transaction_day_list.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// An account's entries on its page: a month of it, or a card's invoice
/// ([query] with an invoice), every row signed from the account's side
/// and opening its form. A month also shows its opening and closing
/// balances and each day's balance at its end ([showBalances]); a card's
/// invoice needs none, its summary goes from the previous balance to what
/// is left. The days after today also list what the recurrences will
/// record there ("Projected", [scheduledEntriesProvider]), and the
/// balances count it. Fifty at a time: the page reads the next ones as the
/// end comes into view ([onFill] after a page that may leave the screen
/// unfilled, [onLoadMore] from "Load more"). While another month loads,
/// the last one stays, dimmed. "See in Transactions" opens the same
/// entries there, to search and filter them. A sliver
/// ([MonthraPage.slivers]): only the rows near the screen are built.
class AccountStatement extends ConsumerStatefulWidget {
  const new({
    required this.account,
    required this.query,
    required this.title,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.onLoadMore,
    required this.onFill,
    this.header,
    this.showBalances = false,
    this.offerNew = false,
    super.key,
  });

  final Account account;

  /// The account's entries: a month, or a card's invoice.
  final TransactionsQuery query;
  final String title;
  final String emptyTitle;
  final String emptyMessage;
  final VoidCallback onLoadMore;
  final VoidCallback onFill;

  /// Above the entries: the month switcher.
  final Widget? header;

  /// The month's opening and closing balances and each day's at its end.
  final bool showBalances;

  /// An empty month offers a new transaction from the account.
  final bool offerNew;

  @override
  ConsumerState<AccountStatement> createState() => _AccountStatementState();
}

class _AccountStatementState extends ConsumerState<AccountStatement> {
  /// What showed last, kept on screen (dimmed) while another query loads.
  ({TransactionsFeedState feed, List<Transaction> scheduled})? _shown;

  void _retry() {
    ref
      ..invalidate(transactionsFeedProvider(widget.query))
      ..invalidate(upcomingBetweenProvider)
      ..invalidate(recurrencesProvider)
      ..invalidate(categoriesProvider);
    if (widget.showBalances) {
      ref.invalidate(
        statementBalancesProvider(widget.account.id, widget.query.month),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final account = widget.account;
    final feed = ref.watch(transactionsFeedProvider(widget.query));
    final scheduled = ref.watch(scheduledEntriesProvider(widget.query));
    final accounts = ref.watch(accountsProvider).value ?? const [];
    final categories = ref.watch(categoriesProvider);
    final balances = widget.showBalances
        ? ref.watch(statementBalancesProvider(account.id, widget.query.month))
        : null;
    final current = YearMonth.of(ref.watch(clockProvider)());

    Widget list(TransactionsFeedState f, List<Transaction> s) {
      final closing = balances?.value?.closing;
      final days = closing == null
          ? null
          : endOfDayBalances(
              [
                for (final e in mergeScheduled(
                  f.items,
                  s,
                  complete: !f.hasMore,
                ))
                  e.transaction,
              ],
              accountId: account.id,
              closing: closing,
            );
      return TransactionDayList(
        feed: f,
        scheduled: s,
        accounts: {for (final a in accounts) a.id: a},
        categories: {
          for (final c in categories.value ?? const <Category>[]) c.id: c,
        },
        today: ref.read(clockProvider)(),
        perspective: account.id,
        onLoadMore: widget.onLoadMore,
        dayTrailing: days == null
            ? null
            : (day) => switch (days[day]) {
                final balance? => _DayBalance(
                  balance: balance,
                  account: account,
                ),
                null => null,
              },
      );
    }

    final Widget body;
    if ((feed.value, scheduled.value, categories.value) case (
      final f?,
      final s?,
      _?,
    )) {
      _shown = (feed: f, scheduled: s);
      if (f.hasMore && !f.loadingMore && f.moreError == null) widget.onFill();
      body = f.items.isEmpty && s.isEmpty ? _empty(context) : list(f, s);
    } else if (_shown case final shown?
        when feed.isLoading || scheduled.isLoading || categories.isLoading) {
      body = DimmedSliver(
        label: l10n.accountStatementLoading,
        sliver: shown.feed.items.isEmpty && shown.scheduled.isEmpty
            ? _empty(context)
            : list(shown.feed, shown.scheduled),
      );
    } else if (feed.error ?? scheduled.error ?? categories.error
        case final error?) {
      body = SliverBlock(
        child: ErrorState(
          title: l10n.accountStatementLoadError,
          message: error is ApiException ? l10n.apiError(error).message : null,
          onRetry: _retry,
          retryLabel: l10n.appRetry,
        ),
      );
    } else {
      body = SliverBlock(
        child: TransactionListSkeleton(label: l10n.accountStatementLoading),
      );
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverBlock(
          child: MonthraSection(
            title: Text(widget.title),
            trailing: MonthraTapTarget(
              child: ShadButton.link(
                size: ShadButtonSize.sm,
                onPressed: () => context.go(widget.query.location(current)),
                child: ButtonLabel(l10n.accountStatementSeeAll),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.header case final header?) ...[
                  header,
                  const SizedBox(height: MonthraSpacing.x4),
                ],
                if (balances?.value case final edges?) ...[
                  _Edges(
                    opening: edges.opening,
                    closing: edges.closing,
                    account: account,
                  ),
                  const SizedBox(height: MonthraSpacing.x6),
                ],
              ],
            ),
          ),
        ),
        body,
      ],
    );
  }

  Widget _empty(BuildContext context) {
    final l10n = context.l10n;
    final account = widget.account;
    return SliverBlock(
      child: EmptyState(
        icon: widget.query.invoice == null
            ? LucideIcons.arrowLeftRight300
            : LucideIcons.receipt300,
        title: widget.emptyTitle,
        message: widget.emptyMessage,
        action: widget.offerNew && !account.archived
            ? MonthraTapTarget(
                child: ShadButton.outline(
                  onPressed: () => unawaited(
                    showTransactionForm(
                      context,
                      preset: TransactionPreset(accountId: account.id),
                    ),
                  ),
                  leading: const Icon(LucideIcons.plus300),
                  child: ButtonLabel(l10n.shellNewTransaction),
                ),
              )
            : null,
      ),
    );
  }
}

/// The month's opening and closing balances, side by side.
class _Edges extends StatelessWidget {
  const new({
    required this.opening,
    required this.closing,
    required this.account,
  });

  final int opening;
  final int closing;
  final Account account;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final l10n = context.l10n;
    Widget edge(String label, int minor) => MergeSemantics(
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
          AmountText(minor, currency: account.currency),
        ],
      ),
    );
    return Wrap(
      spacing: MonthraSpacing.x8,
      runSpacing: MonthraSpacing.x3,
      children: [
        edge(l10n.accountStatementOpening, opening),
        edge(l10n.accountStatementClosing, closing),
      ],
    );
  }
}

/// Beside a day's heading: the account's balance at the end of that day.
class _DayBalance extends StatelessWidget {
  const new({required this.balance, required this.account});

  final int balance;
  final Account account;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final l10n = context.l10n;
    final money = DisplayFormat.of(context).money(balance, account.currency);
    return Semantics(
      label: l10n.accountStatementDayBalanceSemantics(money),
      child: ExcludeSemantics(
        child: Text(
          l10n.accountStatementDayBalance(money),
          style: theme.textTheme.small.copyWith(
            color: theme.colorScheme.mutedForeground,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
