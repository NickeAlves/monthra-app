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
import 'package:monthra/features/accounts/application/accounts_provider.dart';
import 'package:monthra/features/accounts/data/models/account.dart';
import 'package:monthra/features/categories/application/categories_provider.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/features/recurrences/application/recurrences_providers.dart';
import 'package:monthra/features/recurrences/data/models/recurrence.dart';
import 'package:monthra/features/recurrences/presentation/recurrence_labels.dart';
import 'package:monthra/features/transactions/application/transactions_providers.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';
import 'package:monthra/features/transactions/domain/transactions_query.dart';
import 'package:monthra/features/transactions/presentation/feed_pager.dart';
import 'package:monthra/features/transactions/presentation/transaction_form.dart';
import 'package:monthra/features/transactions/presentation/widgets/transaction_day_list.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The page of one recurrence (`/recurrences/:id`): what it records and
/// how often, its next occurrences, then the transactions it already
/// recorded (newest first, read in pages as the end comes into view).
/// Edit it, end it today (while it runs and has started) or delete it
/// from the header; the transactions it recorded stay either way.
class RecurrenceDetailPage extends ConsumerStatefulWidget {
  const new({required this.id, super.key});

  final String id;

  /// How many next occurrences the page lists.
  static const int upcomingShown = 5;

  @override
  ConsumerState<RecurrenceDetailPage> createState() =>
      _RecurrenceDetailPageState();
}

/// The page's actions that send a request; the running one's button spins.
enum _DetailAction { stop, delete }

class _RecurrenceDetailPageState extends ConsumerState<RecurrenceDetailPage> {
  _DetailAction? _running;

  final ScrollController _scroll = ScrollController();
  late final FeedPager _pager;

  @override
  void initState() {
    super.initState();
    _pager = FeedPager(_scroll, _loadMore);
  }

  @override
  void dispose() {
    _pager.dispose();
    _scroll.dispose();
    super.dispose();
  }

  TransactionsQuery get _created => TransactionsQuery(
    month: YearMonth.of(ref.read(clockProvider)()),
    recurrenceId: widget.id,
  );

  void _loadMore() => unawaited(
    ref.read(transactionsFeedProvider(_created).notifier).loadMore(),
  );

  bool get _busy => _running != null;

  AppLocalizations get _l10n => context.l10n;

  void _toast(String title, {String? description, bool destructive = false}) {
    if (!mounted) return;
    showMonthraToast(
      context,
      title: title,
      description: description,
      closeLabel: _l10n.appClose,
      destructive: destructive,
    );
  }

  Future<void> _run(_DetailAction which, Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _running = which);
    try {
      await action();
    } on ApiException catch (e) {
      _toast(
        _l10n.recurrenceActionFailed,
        description: _l10n.apiError(e).message,
        destructive: true,
      );
      // It may have changed elsewhere (a start moved past today, a
      // deletion): show it as the server has it.
      if (e is ApiProblemException) ref.invalidate(recurrencesProvider);
    } finally {
      if (mounted) setState(() => _running = null);
    }
  }

  Future<void> _stop(Recurrence recurrence) async {
    final l10n = _l10n;
    final confirmed = await showMonthraConfirm(
      context,
      title: l10n.recurrenceStopTitle,
      description: l10n.recurrenceStopMessage,
      confirmLabel: l10n.recurrenceStop,
      cancelLabel: l10n.appCancel,
      barrierLabel: l10n.appClose,
    );
    if (!confirmed || !mounted) return;
    await _run(_DetailAction.stop, () async {
      await ref.read(recurrenceWritesProvider).stop(recurrence.id);
      _toast(l10n.recurrenceStoppedToast);
    });
  }

  Future<void> _delete(Recurrence recurrence) async {
    final l10n = _l10n;
    final confirmed = await showMonthraConfirm(
      context,
      title: l10n.recurrenceDeleteTitle,
      description: l10n.recurrenceDeleteMessage,
      confirmLabel: l10n.recurrenceDelete,
      cancelLabel: l10n.appCancel,
      barrierLabel: l10n.appClose,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await _run(_DetailAction.delete, () async {
      await ref.read(recurrenceWritesProvider).delete(recurrence.id);
      _toast(l10n.recurrenceDeletedToast);
      if (mounted) context.go(AppRoutes.recurrences);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(recurrencesProvider);
    final accounts = ref.watch(accountsProvider);
    final categories = ref.watch(categoriesProvider);
    final back = MonthraPageBack(
      label: l10n.recurrencesTitle,
      onPressed: () => context.go(AppRoutes.recurrences),
    );
    final list = state.value;
    final error = state.error ?? accounts.error ?? categories.error;
    if (list == null || accounts.value == null || categories.value == null) {
      return MonthraPage(
        title: l10n.recurrencesTitle,
        back: back,
        child: error != null && !state.isLoading
            ? ErrorState(
                title: l10n.recurrencesLoadError,
                message: error is ApiException
                    ? l10n.apiError(error).message
                    : null,
                onRetry: () => ref
                  ..invalidate(recurrencesProvider)
                  ..invalidate(accountsProvider)
                  ..invalidate(categoriesProvider),
                retryLabel: l10n.appRetry,
              )
            : TransactionListSkeleton(label: l10n.appLoading),
      );
    }
    final recurrence = list.where((r) => r.id == widget.id).firstOrNull;
    if (recurrence == null) {
      return MonthraPage(
        title: l10n.recurrenceNotFoundTitle,
        back: back,
        child: EmptyState(
          icon: LucideIcons.searchX300,
          title: l10n.recurrenceNotFoundTitle,
          message: l10n.recurrenceNotFoundMessage,
          action: MonthraTapTarget(
            child: ShadButton.outline(
              onPressed: back.onPressed,
              child: ButtonLabel(l10n.recurrencesTitle),
            ),
          ),
        ),
      );
    }
    final lookups = (
      accounts: {for (final a in accounts.value!) a.id: a},
      categories: {for (final c in categories.value!) c.id: c},
    );
    final now = ref.watch(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final narrow = context.monthraBreakpoint == MonthraBreakpoint.mobile;
    final gap = narrow ? MonthraSpacing.x6 : MonthraSpacing.x8;
    // An end before the start is refused: one that has not started is
    // deleted or edited instead.
    final canStop = recurrence.active && !recurrence.startDate.isAfter(today);
    final destructive = ShadTheme.of(context).colorScheme.destructive;
    return MonthraPage.slivers(
      title: recurrenceTitle(
        l10n,
        description: recurrence.description.trim(),
        category: lookups.categories[recurrence.categoryId],
        to: lookups.accounts[recurrence.toAccountId],
        transfer: recurrence.isTransfer,
      ),
      controller: _scroll,
      description: recurrenceRuleOf(context, recurrence),
      back: back,
      actions: [
        MonthraTapTarget(
          child: ShadButton.outline(
            enabled: !_busy,
            onPressed: () =>
                unawaited(showRecurrenceForm(context, recurrence: recurrence)),
            leading: const Icon(LucideIcons.pencil300),
            child: ButtonLabel(l10n.recurrenceEdit),
          ),
        ),
        if (canStop)
          MonthraTapTarget(
            child: ShadButton.outline(
              enabled: !_busy,
              onPressed: () => unawaited(_stop(recurrence)),
              leading: ButtonIcon(
                LucideIcons.circleStop300,
                busy: _running == _DetailAction.stop,
              ),
              child: ButtonLabel(l10n.recurrenceStop),
            ),
          ),
        MonthraTapTarget(
          child: ShadButton.ghost(
            enabled: !_busy,
            onPressed: () => unawaited(_delete(recurrence)),
            foregroundColor: destructive,
            hoverForegroundColor: destructive,
            leading: ButtonIcon(
              LucideIcons.trash2300,
              busy: _running == _DetailAction.delete,
            ),
            child: ButtonLabel(l10n.recurrenceDelete),
          ),
        ),
      ],
      slivers: [
        SliverBlock(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Summary(
                recurrence: recurrence,
                accounts: lookups.accounts,
                categories: lookups.categories,
                today: today,
              ),
              SizedBox(height: gap),
              _NextOccurrences(recurrence: recurrence),
              SizedBox(height: gap),
            ],
          ),
        ),
        _Created(
          query: _created,
          accounts: lookups.accounts,
          categories: lookups.categories,
          onLoadMore: _loadMore,
          onFill: _pager.fill,
        ),
      ],
    );
  }
}

/// A label over its value.
class _Fact extends StatelessWidget {
  const new({required this.label, required this.child});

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

/// The amount (and what arrives, between currencies), the account(s), the
/// category, the tags and the rule's days.
class _Summary extends StatelessWidget {
  const new({
    required this.recurrence,
    required this.accounts,
    required this.categories,
    required this.today,
  });

  final Recurrence recurrence;
  final Map<String, Account> accounts;
  final Map<String, Category> categories;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = DisplayFormat.of(context);
    final r = recurrence;
    String accountName(String? id) =>
        accounts[id]?.name ?? l10n.transactionsUnknownAccount;
    final category = categories[r.categoryId];
    final next = r.nextDate;
    final end = r.endDate;
    final toAmount = r.toAmount;
    final toCurrency = r.toCurrency;
    return MonthraSection(
      divider: false,
      child: Wrap(
        spacing: MonthraSpacing.x8,
        runSpacing: MonthraSpacing.x5,
        children: [
          _Fact(
            label: l10n.transactionFormAmount,
            child: AmountText(
              r.amount,
              currency: r.currency,
              size: AmountSize.title,
              kind: switch (r.kind) {
                _ when !r.active => AmountKind.neutral,
                TransactionKind.expense => AmountKind.expense,
                TransactionKind.income => AmountKind.income,
                TransactionKind.transfer ||
                TransactionKind.unknown => AmountKind.neutral,
              },
            ),
          ),
          if (toAmount != null &&
              toCurrency != null &&
              toCurrency != r.currency)
            _Fact(
              label: l10n.transactionFormToAmount,
              child: AmountText(
                toAmount,
                currency: toCurrency,
                size: AmountSize.title,
              ),
            ),
          if (r.isTransfer) ...[
            _Fact(
              label: l10n.transactionFormFromAccount,
              child: Text(accountName(r.accountId)),
            ),
            _Fact(
              label: l10n.transactionFormToAccount,
              child: Text(accountName(r.toAccountId)),
            ),
          ] else ...[
            _Fact(
              label: l10n.transactionFormAccount,
              child: Text(accountName(r.accountId)),
            ),
            _Fact(
              label: l10n.transactionFormCategory,
              child: category == null
                  ? Text(l10n.transactionsUncategorized)
                  : CategoryBadge(color: category.color, label: category.name),
            ),
          ],
          _Fact(
            label: l10n.recurrenceDetailRule,
            child: Text(recurrenceRuleOf(context, r)),
          ),
          _Fact(
            label: l10n.recurrenceDetailStart,
            child: Text(format.day(r.startDate)),
          ),
          _Fact(
            label: l10n.recurrenceDetailEnd,
            child: Text(switch ((next, end)) {
              (null, final end?) => l10n.recurrencesEndedOn(format.day(end)),
              (null, null) => l10n.recurrencesEnded,
              (_, final end?) => format.day(end),
              (_, null) => l10n.recurrenceDetailNoEnd,
            }),
          ),
          if (next != null)
            _Fact(
              label: l10n.recurrenceDetailNext,
              child: Text(
                format.weekdayDay(next, withYear: next.year != today.year),
              ),
            ),
          if (r.tags.isNotEmpty)
            _Fact(
              label: l10n.tagsLabel,
              child: Text(r.tags.map((t) => '#$t').join(' ')),
            ),
        ],
      ),
    );
  }
}

/// The recurrence's next days within a year, each with its amount (and
/// a card leg's invoice).
class _NextOccurrences extends ConsumerWidget {
  const new({required this.recurrence});

  final Recurrence recurrence;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final format = DisplayFormat.of(context);
    final muted = theme.textTheme.muted.copyWith(
      color: theme.colorScheme.mutedForeground,
    );
    final today = ref.watch(clockProvider)();
    final Widget body;
    if (!recurrence.active) {
      body = Text(l10n.recurrenceDetailUpcomingEmpty, style: muted);
    } else {
      const days = RecurrenceLimits.maxUpcomingDays;
      final state = ref.watch(upcomingOccurrencesProvider(days));
      if (state.value case final all?) {
        final mine = all
            .where((o) => o.recurrenceId == recurrence.id)
            .take(RecurrenceDetailPage.upcomingShown)
            .toList();
        body = mine.isEmpty
            ? Text(l10n.recurrenceDetailUpcomingEmpty, style: muted)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final o in mine)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: MonthraSpacing.x2,
                      ),
                      child: MergeSemantics(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    format.weekdayDay(
                                      o.date,
                                      withYear: o.date.year != today.year,
                                    ),
                                  ),
                                  if (o.invoiceMonth ?? o.toInvoiceMonth
                                      case final invoice?)
                                    Text(
                                      '${l10n.transactionFormInvoice} · '
                                      '${format.monthCompact(invoice)}',
                                      style: muted,
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: MonthraSpacing.x4),
                            AmountText(
                              o.amount,
                              currency: o.currency,
                              alignment: AlignmentDirectional.centerEnd,
                              kind: switch (o.kind) {
                                TransactionKind.expense => AmountKind.expense,
                                TransactionKind.income => AmountKind.income,
                                TransactionKind.transfer ||
                                TransactionKind.unknown => AmountKind.neutral,
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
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
    }
    return MonthraSection(
      title: Semantics(
        header: true,
        child: Text(l10n.recurrenceDetailUpcoming),
      ),
      child: body,
    );
  }
}

/// The transactions the recurrence recorded, by day, newest first; fifty
/// at a time.
class _Created extends ConsumerWidget {
  const new({
    required this.query,
    required this.accounts,
    required this.categories,
    required this.onLoadMore,
    required this.onFill,
  });

  final TransactionsQuery query;
  final Map<String, Account> accounts;
  final Map<String, Category> categories;
  final VoidCallback onLoadMore;
  final VoidCallback onFill;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final feed = ref.watch(transactionsFeedProvider(query));
    final Widget body;
    if (feed.value case final f?) {
      if (f.hasMore && !f.loadingMore && f.moreError == null) onFill();
      body = f.items.isEmpty
          ? SliverBlock(
              child: Text(
                l10n.recurrenceDetailCreatedEmpty,
                style: theme.textTheme.muted.copyWith(
                  color: theme.colorScheme.mutedForeground,
                ),
              ),
            )
          : TransactionDayList(
              feed: f,
              accounts: accounts,
              categories: categories,
              today: ref.read(clockProvider)(),
              onLoadMore: onLoadMore,
            );
    } else if (feed.error case final error?) {
      body = SliverBlock(
        child: ErrorState(
          title: l10n.recurrencesLoadError,
          message: error is ApiException ? l10n.apiError(error).message : null,
          onRetry: () => ref.invalidate(transactionsFeedProvider(query)),
          retryLabel: l10n.appRetry,
        ),
      );
    } else {
      body = SliverBlock(
        child: TransactionListSkeleton(label: l10n.appLoading),
      );
    }
    return SliverMainAxisGroup(
      slivers: [
        SliverBlock(
          child: MonthraSection(
            title: Semantics(
              header: true,
              child: Text(l10n.recurrenceDetailCreated),
            ),
            child: const SizedBox.shrink(),
          ),
        ),
        body,
      ],
    );
  }
}
