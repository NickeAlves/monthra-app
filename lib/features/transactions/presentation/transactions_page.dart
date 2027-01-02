import 'dart:async';

import 'package:flutter/services.dart';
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
import 'package:monthra/features/accounts/presentation/account_form.dart';
import 'package:monthra/features/categories/application/categories_provider.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/features/recurrences/application/recurrences_providers.dart';
import 'package:monthra/features/transactions/application/transactions_providers.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';
import 'package:monthra/features/transactions/domain/transactions_query.dart';
import 'package:monthra/features/transactions/presentation/feed_pager.dart';
import 'package:monthra/features/transactions/presentation/transaction_filters.dart';
import 'package:monthra/features/transactions/presentation/transaction_form.dart';
import 'package:monthra/features/transactions/presentation/transaction_labels.dart';
import 'package:monthra/features/transactions/presentation/widgets/transaction_day_list.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// What the list needs besides the transactions: names and icons.
typedef _Lookups = ({
  Map<String, Account> accounts,
  Map<String, Category> categories,
});

/// The transactions of a month (§1.3), newest day first, under the
/// filters of the address (`/transactions?month&account&category&kind&tag&q`,
/// see [TransactionsQuery]): a link or the browser's back moves them too.
/// A card's invoice (`&invoice=`, from the account page) takes the month's
/// place: a chip instead of the month switcher.
/// Fifty at a time, the next ones read as the end of the list comes into
/// view (or through "Load more"). While another month or filter loads, the
/// last list stays on screen, dimmed. A row opens the transaction's form.
/// The days after today also list what the recurrences will record on them
/// ("Projected", [scheduledEntriesProvider], under the same filters); such
/// a row opens its recurrence.
class TransactionsPage extends ConsumerStatefulWidget {
  const new({required this.uri, super.key});

  /// The page's address, whose query says what shows.
  final Uri uri;

  /// How long the search waits for the typing to stop.
  static const Duration searchDelay = Duration(milliseconds: 300);

  @override
  ConsumerState<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends ConsumerState<TransactionsPage> {
  final ScrollController _scroll = ScrollController();
  late final FeedPager _pager;
  late final TextEditingController _search = TextEditingController(
    text: _query.search ?? '',
  );
  Timer? _searchTimer;

  /// What showed last, kept on screen (dimmed) while another query loads.
  ({TransactionsFeedState feed, List<Transaction> scheduled, _Lookups lookups})?
  _shown;

  YearMonth get _current => YearMonth.of(ref.read(clockProvider)());

  TransactionsQuery get _query =>
      TransactionsQuery.fromUri(widget.uri, _current);

  @override
  void initState() {
    super.initState();
    _pager = FeedPager(_scroll, _loadMore);
  }

  @override
  void didUpdateWidget(TransactionsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The address moved without the field (back, a link, a chip): follow.
    final search = _query.search ?? '';
    if (TransactionsQuery.fromUri(oldWidget.uri, _current).search !=
            _query.search &&
        _search.text.trim() != search) {
      _searchTimer?.cancel();
      _search.text = search;
    }
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _pager.dispose();
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  void _go(TransactionsQuery query) => context.go(query.location(_current));

  void _loadMore() =>
      unawaited(ref.read(transactionsFeedProvider(_query).notifier).loadMore());

  void _searchChanged(String text) {
    _searchTimer?.cancel();
    _searchTimer = Timer(TransactionsPage.searchDelay, () => _searchNow(text));
    setState(() {});
  }

  void _searchNow(String text) {
    _searchTimer?.cancel();
    final q = text.trim();
    final query = _query;
    if ((query.search ?? '') == q) return;
    _go(query.copyWith(search: q.isEmpty ? null : q));
  }

  void _refresh(TransactionsQuery query) {
    ref
      ..invalidate(transactionsFeedProvider(query))
      ..invalidate(upcomingBetweenProvider)
      ..invalidate(accountsProvider)
      ..invalidate(categoriesProvider);
  }

  Future<void> _openFilters(TransactionsQuery query, _Lookups lookups) async {
    final next = await showTransactionFilters(
      context,
      query: query,
      accounts: lookups.accounts.values.toList(),
      categories: lookups.categories.values.toList(),
    );
    if (next != null && next != query && mounted) _go(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = YearMonth.of(ref.watch(clockProvider)());
    final query = TransactionsQuery.fromUri(widget.uri, current);
    final provider = transactionsFeedProvider(query);
    // A refresh that fails keeps the list: say so in a toast.
    ref.listen(provider, (_, next) {
      if (next case AsyncError(:final error) when next.hasValue) {
        showMonthraToast(
          context,
          title: l10n.transactionsLoadError,
          description: error is ApiException
              ? l10n.apiError(error).message
              : null,
          closeLabel: l10n.appClose,
          destructive: true,
        );
      }
    });
    final feed = ref.watch(provider);
    final scheduled = ref.watch(scheduledEntriesProvider(query));
    final accounts = ref.watch(accountsProvider);
    final categories = ref.watch(categoriesProvider);
    final lookups = switch ((accounts.value, categories.value)) {
      (final a?, final c?) => (
        accounts: {for (final x in a) x.id: x},
        categories: {for (final x in c) x.id: x},
      ),
      _ => null,
    };

    final Widget body;
    if (accounts.value case []) {
      body = SliverBlock(
        child: EmptyState(
          icon: LucideIcons.wallet300,
          title: l10n.transactionsNoAccountsTitle,
          message: l10n.transactionsNoAccountsMessage,
          action: MonthraTapTarget(
            child: ShadButton(
              onPressed: () => showAccountForm(context),
              leading: const Icon(LucideIcons.plus300),
              child: ButtonLabel(l10n.accountsCreateFirst),
            ),
          ),
        ),
      );
    } else if ((feed.value, scheduled.value, lookups) case (
      final f?,
      final s?,
      final l?,
    )) {
      _shown = (feed: f, scheduled: s, lookups: l);
      if (f.hasMore && !f.loadingMore && f.moreError == null) _pager.fill();
      body = _list(query, f, s, l, current);
    } else if (_shown case final shown?
        when feed.isLoading ||
            scheduled.isLoading ||
            accounts.isLoading ||
            categories.isLoading) {
      body = DimmedSliver(
        label: l10n.transactionsLoading,
        sliver: _list(
          query,
          shown.feed,
          shown.scheduled,
          shown.lookups,
          current,
        ),
      );
    } else if (feed.error ??
            scheduled.error ??
            accounts.error ??
            categories.error
        case final error?) {
      body = SliverBlock(
        child: ErrorState(
          title: l10n.transactionsLoadError,
          message: error is ApiException ? l10n.apiError(error).message : null,
          onRetry: () => _refresh(query),
          retryLabel: l10n.appRetry,
        ),
      );
    } else {
      body = SliverBlock(
        child: TransactionListSkeleton(label: l10n.transactionsLoading),
      );
    }

    final mobile = context.monthraBreakpoint == MonthraBreakpoint.mobile;
    return MonthraPage.slivers(
      title: l10n.navTransactions,
      controller: _scroll,
      actions: [
        // An invoice spans its own days: its chip stands for the month.
        if (query.invoice == null)
          MonthSwitcher(
            month: query.month,
            current: current,
            onChanged: (month) => _go(query.copyWith(month: month)),
            labels: (
              previous: l10n.dashboardPreviousMonth,
              next: l10n.dashboardNextMonth,
              current: l10n.dashboardThisMonth,
            ),
          ),
        // On a phone the bar's (+) does it.
        if (!mobile && accounts.value?.isNotEmpty == true)
          MonthraTapTarget(
            child: ShadButton(
              onPressed: () => showTransactionForm(context),
              leading: const Icon(LucideIcons.plus300),
              child: ButtonLabel(l10n.shellNewTransaction),
            ),
          ),
      ],
      slivers: [
        if (accounts.value?.isNotEmpty ?? true)
          SliverBlock(
            key: const ValueKey('toolbar'),
            child: Padding(
              padding: const EdgeInsets.only(bottom: MonthraSpacing.x6),
              child: _Toolbar(
                search: _search,
                query: query,
                lookups: lookups,
                onSearch: _searchChanged,
                onSearchNow: _searchNow,
                onFilters: lookups == null
                    ? null
                    : () => _openFilters(query, lookups),
                onChange: _go,
              ),
            ),
          ),
        body,
      ],
    );
  }

  /// The list as a sliver, or why it is empty.
  Widget _list(
    TransactionsQuery query,
    TransactionsFeedState feed,
    List<Transaction> scheduled,
    _Lookups lookups,
    YearMonth current,
  ) {
    final l10n = context.l10n;
    if (feed.items.isEmpty && scheduled.isEmpty) {
      // An invoice comes with its card: those two alone narrow nothing.
      if (query.filterCount > (query.invoice == null ? 0 : 2)) {
        return SliverBlock(
          child: EmptyState(
            icon: LucideIcons.searchX300,
            title: l10n.transactionsNoMatchTitle,
            message: l10n.transactionsNoMatchMessage,
            action: MonthraTapTarget(
              child: ShadButton.outline(
                onPressed: () => _go(query.cleared),
                child: ButtonLabel(l10n.transactionsFiltersClear),
              ),
            ),
          ),
        );
      }
      final format = DisplayFormat.of(context);
      return SliverBlock(
        child: EmptyState(
          icon: LucideIcons.arrowLeftRight300,
          title: switch (query.invoice) {
            final invoice? => l10n.transactionsInvoiceEmptyTitle(
              format.monthCompact(invoice),
            ),
            null => l10n.transactionsEmptyTitle(format.month(query.month)),
          },
          message: l10n.transactionsEmptyMessage,
          action: MonthraTapTarget(
            child: ShadButton(
              onPressed: () => showTransactionForm(context),
              leading: const Icon(LucideIcons.plus300),
              child: ButtonLabel(l10n.shellNewTransaction),
            ),
          ),
        ),
      );
    }
    return TransactionDayList(
      feed: feed,
      scheduled: scheduled,
      accounts: lookups.accounts,
      categories: lookups.categories,
      today: ref.read(clockProvider)(),
      onLoadMore: _loadMore,
    );
  }
}

/// The search field, the filters button and the filters that are on, each
/// a button that turns it off.
class _Toolbar extends StatelessWidget {
  const new({
    required this.search,
    required this.query,
    required this.lookups,
    required this.onSearch,
    required this.onSearchNow,
    required this.onFilters,
    required this.onChange,
  });

  final TextEditingController search;
  final TransactionsQuery query;
  final _Lookups? lookups;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onSearchNow;
  final VoidCallback? onFilters;
  final ValueChanged<TransactionsQuery> onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = query.filterCount - (query.search == null ? 0 : 1);
    final accountName = lookups?.accounts[query.accountId]?.name;
    final categoryName = lookups?.categories[query.categoryId]?.name;
    final chips = <(String, TransactionsQuery)>[
      if (query.kind case final kind?)
        (transactionKindPluralLabel(l10n, kind), query.copyWith(kind: null)),
      // Without its card the invoice goes too, back to its month.
      if (query.accountId != null)
        (
          accountName ?? l10n.transactionsFilterAccount,
          query.copyWith(
            accountId: null,
            invoice: null,
            month: query.invoice ?? query.month,
          ),
        ),
      if (query.invoice case final invoice?)
        (
          l10n.transactionsInvoiceChip(
            DisplayFormat.of(context).monthCompact(invoice),
          ),
          query.copyWith(invoice: null, month: invoice),
        ),
      if (query.categoryId != null)
        (
          categoryName ?? l10n.transactionsFilterCategory,
          query.copyWith(categoryId: null),
        ),
      if (query.tag case final tag?) ('#$tag', query.copyWith(tag: null)),
      if (query.search case final text?)
        (l10n.transactionsSearchChip(text), query.copyWith(search: null)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: ShadInput(
                controller: search,
                placeholder: Text(l10n.transactionsSearch),
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.symmetric(
                  horizontal: MonthraSpacing.x3,
                ),
                // As tall as the inside of the field with its clear button,
                // so the field never changes height and its text is centered.
                leading: SizedBox(
                  height: switch (context.monthraDensity) {
                    MonthraDensity.touch => MonthraLayout.minTouchTarget,
                    MonthraDensity.pointer => MonthraLayout.controlHeight - 2,
                  },
                  child: const Padding(
                    padding: EdgeInsetsDirectional.only(end: MonthraSpacing.x2),
                    child: Icon(LucideIcons.search300, size: 16),
                  ),
                ),
                trailing: search.text.isEmpty
                    ? null
                    : MonthraTapTarget(
                        child: ShadIconButton.ghost(
                          width: MonthraLayout.controlHeight - 8,
                          height: MonthraLayout.controlHeight - 8,
                          onPressed: () {
                            search.clear();
                            onSearchNow('');
                          },
                          icon: Icon(
                            LucideIcons.x300,
                            size: 16,
                            semanticLabel: l10n.transactionsClearSearch,
                          ),
                        ),
                      ),
                maxLength: TransactionLimits.maxSearch,
                maxLengthEnforcement: MaxLengthEnforcement.enforced,
                textInputAction: TextInputAction.search,
                onChanged: onSearch,
                onSubmitted: onSearchNow,
              ),
            ),
            const SizedBox(width: MonthraSpacing.x2),
            MonthraTapTarget(
              child: ShadButton.outline(
                onPressed: onFilters,
                leading: const Icon(LucideIcons.slidersHorizontal300),
                // The badge has a fixed height: its figure stops growing at
                // 1.3x, like the charts' labels (the label reads the count).
                trailing: count == 0
                    ? null
                    : ExcludeSemantics(
                        child: MediaQuery.withClampedTextScaling(
                          maxScaleFactor: 1.3,
                          child: ShadBadge(child: Text('$count')),
                        ),
                      ),
                child: ButtonLabel(
                  l10n.transactionsFilters,
                  semanticsLabel: l10n.transactionsFiltersActive(count),
                ),
              ),
            ),
          ],
        ),
        if (chips.isNotEmpty) ...[
          const SizedBox(height: MonthraSpacing.x3),
          Wrap(
            spacing: MonthraSpacing.x2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final (label, without) in chips)
                MonthraTapTarget(
                  child: ShadButton.secondary(
                    size: ShadButtonSize.sm,
                    onPressed: () => onChange(without),
                    trailing: const Icon(LucideIcons.x300, size: 14),
                    child: ButtonLabel(
                      label,
                      semanticsLabel: l10n.transactionsFilterRemove(label),
                    ),
                  ),
                ),
              if (chips.length > 1)
                MonthraTapTarget(
                  child: ShadButton.link(
                    size: ShadButtonSize.sm,
                    onPressed: () => onChange(query.cleared),
                    child: ButtonLabel(l10n.transactionsFiltersClear),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
