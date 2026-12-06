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
import 'package:monthra/features/transactions/application/transactions_providers.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';
import 'package:monthra/features/transactions/domain/transaction_rules.dart';
import 'package:monthra/features/transactions/domain/transactions_query.dart';
import 'package:monthra/features/transactions/presentation/transaction_filters.dart';
import 'package:monthra/features/transactions/presentation/transaction_form.dart';
import 'package:monthra/features/transactions/presentation/transaction_labels.dart';
import 'package:monthra/features/transactions/presentation/widgets/transaction_row.dart';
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
/// Fifty at a time, the next ones read as the end of the list comes into
/// view (or through "Load more"). While another month or filter loads, the
/// last list stays on screen, dimmed. A row opens the transaction's form.
class TransactionsPage extends ConsumerStatefulWidget {
  const new({required this.uri, super.key});

  /// The page's address, whose query says what shows.
  final Uri uri;

  /// How close to the end of the list (in pixels) the next page is read.
  static const double loadAhead = 480;

  /// How long the search waits for the typing to stop.
  static const Duration searchDelay = Duration(milliseconds: 300);

  @override
  ConsumerState<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends ConsumerState<TransactionsPage> {
  final ScrollController _scroll = ScrollController();
  late final TextEditingController _search = TextEditingController(
    text: _query.search ?? '',
  );
  Timer? _searchTimer;

  /// What showed last, kept on screen (dimmed) while another query loads.
  ({TransactionsFeedState feed, _Lookups lookups})? _shown;

  /// A check for a list too short to scroll is waiting for the frame.
  bool _fillScheduled = false;

  YearMonth get _current => YearMonth.of(ref.read(clockProvider)());

  TransactionsQuery get _query =>
      TransactionsQuery.fromUri(widget.uri, _current);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_nearEnd);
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
    _scroll
      ..removeListener(_nearEnd)
      ..dispose();
    _search.dispose();
    super.dispose();
  }

  void _go(TransactionsQuery query) => context.go(query.location(_current));

  void _nearEnd() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.extentAfter < TransactionsPage.loadAhead) {
      _loadMore();
    }
  }

  void _loadMore() =>
      unawaited(ref.read(transactionsFeedProvider(_query).notifier).loadMore());

  /// After a page comes in, a list that still does not reach
  /// [TransactionsPage.loadAhead] past the screen reads the next one.
  void _fillScreen() {
    if (_fillScheduled) return;
    _fillScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fillScheduled = false;
      if (mounted) _nearEnd();
    });
  }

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
      body = EmptyState(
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
      );
    } else if ((feed.value, lookups) case (final f?, final l?)) {
      _shown = (feed: f, lookups: l);
      if (f.hasMore && !f.loadingMore && f.moreError == null) _fillScreen();
      body = _list(query, f, l, current);
    } else if (_shown case final shown?
        when feed.isLoading || accounts.isLoading || categories.isLoading) {
      body = Semantics(
        container: true,
        label: l10n.transactionsLoading,
        liveRegion: true,
        child: ExcludeSemantics(
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: 0.5,
              duration: MonthraMotion.of(context, MonthraMotion.fast),
              curve: MonthraMotion.curve,
              child: _list(query, shown.feed, shown.lookups, current),
            ),
          ),
        ),
      );
    } else if (feed.error ?? accounts.error ?? categories.error
        case final error?) {
      body = ErrorState(
        title: l10n.transactionsLoadError,
        message: error is ApiException ? l10n.apiError(error).message : null,
        onRetry: () => _refresh(query),
        retryLabel: l10n.appRetry,
      );
    } else {
      body = const _ListSkeleton();
    }

    final mobile = context.monthraBreakpoint == MonthraBreakpoint.mobile;
    return MonthraPage(
      title: l10n.navTransactions,
      controller: _scroll,
      actions: [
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (accounts.value?.isNotEmpty ?? true) ...[
            _Toolbar(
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
            const SizedBox(height: MonthraSpacing.x6),
          ],
          body,
        ],
      ),
    );
  }

  Widget _list(
    TransactionsQuery query,
    TransactionsFeedState feed,
    _Lookups lookups,
    YearMonth current,
  ) {
    final l10n = context.l10n;
    if (feed.items.isEmpty) {
      if (query.hasFilters) {
        return EmptyState(
          icon: LucideIcons.searchX300,
          title: l10n.transactionsNoMatchTitle,
          message: l10n.transactionsNoMatchMessage,
          action: MonthraTapTarget(
            child: ShadButton.outline(
              onPressed: () => _go(query.cleared),
              child: ButtonLabel(l10n.transactionsFiltersClear),
            ),
          ),
        );
      }
      return EmptyState(
        icon: LucideIcons.arrowLeftRight300,
        title: l10n.transactionsEmptyTitle(
          DisplayFormat.of(context).month(query.month),
        ),
        message: l10n.transactionsEmptyMessage,
        action: MonthraTapTarget(
          child: ShadButton(
            onPressed: () => showTransactionForm(context),
            leading: const Icon(LucideIcons.plus300),
            child: ButtonLabel(l10n.shellNewTransaction),
          ),
        ),
      );
    }
    final today = ref.read(clockProvider)();
    final days = groupByDay(feed.items);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, day) in days.indexed) ...[
          if (i > 0) const SizedBox(height: MonthraSpacing.x6),
          MonthraSection(
            divider: i > 0,
            title: Semantics(
              header: true,
              child: Text(dayHeading(context, day.day, today)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final t in day.items)
                  TransactionRow(
                    key: ValueKey(t.id),
                    transaction: t,
                    accounts: lookups.accounts,
                    categories: lookups.categories,
                    today: today,
                    onPressed: () =>
                        showTransactionForm(context, transaction: t),
                  ),
              ],
            ),
          ),
        ],
        if (feed.hasMore) ...[
          const SizedBox(height: MonthraSpacing.x6),
          _MoreFooter(feed: feed, onLoad: _loadMore),
        ],
      ],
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
      if (query.accountId != null)
        (
          accountName ?? l10n.transactionsFilterAccount,
          query.copyWith(accountId: null),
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
                constraints: BoxConstraints(
                  minHeight: context.monthraDensity.fieldHeight,
                ),
                leading: const Padding(
                  padding: EdgeInsetsDirectional.only(end: MonthraSpacing.x2),
                  child: Icon(LucideIcons.search300, size: 16),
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

/// The end of a list with more to read: "Load more" (spinning while a page
/// comes), or what failed and a retry.
class _MoreFooter extends StatelessWidget {
  const new({required this.feed, required this.onLoad});

  final TransactionsFeedState feed;
  final VoidCallback onLoad;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final failed = feed.moreError != null;
    return Column(
      children: [
        if (failed) ...[
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.transactionsLoadMoreError,
              textAlign: TextAlign.center,
              style: theme.textTheme.small.copyWith(
                color: theme.colorScheme.destructive,
              ),
            ),
          ),
          const SizedBox(height: MonthraSpacing.x2),
        ],
        MonthraTapTarget(
          child: ShadButton.outline(
            enabled: !feed.loadingMore,
            onPressed: onLoad,
            child: ButtonLabel(
              failed ? l10n.appRetry : l10n.transactionsLoadMore,
              busy: feed.loadingMore,
            ),
          ),
        ),
      ],
    );
  }
}

/// The first load: a few day sections of rows.
class _ListSkeleton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    Widget row() => Padding(
      padding: const EdgeInsets.symmetric(vertical: MonthraSpacing.x2),
      child: Row(
        children: [
          Skeleton(
            width: CategoryIconSize.md.box,
            height: CategoryIconSize.md.box,
            radius: MonthraRadii.mdAll,
          ),
          const SizedBox(width: MonthraSpacing.x3),
          const Expanded(child: SkeletonText(lines: 2)),
          const SizedBox(width: MonthraSpacing.x6),
          const Skeleton(width: 72),
        ],
      ),
    );
    return Semantics(
      container: true,
      label: context.l10n.transactionsLoading,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var day = 0; day < 2; day++) ...[
              if (day > 0) const SizedBox(height: MonthraSpacing.x6),
              const Skeleton(width: 120),
              const SizedBox(height: MonthraSpacing.x3),
              for (var i = 0; i < 3; i++) row(),
            ],
          ],
        ),
      ),
    );
  }
}
