import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:monthra/app/routes.dart';
import 'package:monthra/core/dates/clock.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/format/display_format.dart';
import 'package:monthra/core/forms/form_alert.dart';
import 'package:monthra/core/network/api_error_text.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/core/network/api_problem.dart';
import 'package:monthra/features/accounts/application/accounts_provider.dart';
import 'package:monthra/features/accounts/data/models/account.dart';
import 'package:monthra/features/accounts/data/models/invoice.dart';
import 'package:monthra/features/accounts/domain/card_cycle.dart';
import 'package:monthra/features/accounts/presentation/account_form.dart';
import 'package:monthra/features/accounts/presentation/account_labels.dart';
import 'package:monthra/features/accounts/presentation/accounts_page.dart';
import 'package:monthra/features/accounts/presentation/widgets/account_statement.dart';
import 'package:monthra/features/accounts/presentation/widgets/account_tile.dart';
import 'package:monthra/features/accounts/presentation/widgets/invoice_views.dart';
import 'package:monthra/features/transactions/application/transactions_providers.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';
import 'package:monthra/features/transactions/domain/transaction_rules.dart';
import 'package:monthra/features/transactions/domain/transactions_query.dart';
import 'package:monthra/features/transactions/presentation/feed_pager.dart';
import 'package:monthra/features/transactions/presentation/transaction_form.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The page of one account (`/accounts/:id`): its balance today (and with
/// the future transactions), then its statement: a month of it
/// (`?month=YYYY-MM`, this one by default) with each day's closing
/// balance. A credit card shows its limit and its invoices instead
/// (`?invoice=YYYY-MM` picks one; the one open today by default): the
/// invoice in focus, "Pay invoice", its entries, then the months around
/// it. Edit, archive (or bring back) and delete it from the header.
class AccountDetailPage extends ConsumerStatefulWidget {
  const new({required this.id, this.invoice, this.month, super.key});

  final String id;

  /// The invoice the address asks for; null for the open one.
  final YearMonth? invoice;

  /// The statement's month the address asks for; null for this one.
  final YearMonth? month;

  /// The invoice [uri] asks for (`?invoice=`).
  static YearMonth? invoiceOf(Uri uri) =>
      YearMonth.tryParse(uri.queryParameters['invoice']);

  /// The statement's month [uri] asks for (`?month=`).
  static YearMonth? monthOf(Uri uri) =>
      YearMonth.tryParse(uri.queryParameters['month']);

  /// The address of account [id] showing [month]'s statement (none for
  /// [current]).
  static String monthLocation(String id, YearMonth month, YearMonth current) =>
      month == current
      ? AppRoutes.account(id)
      : Uri(
          path: AppRoutes.account(id),
          queryParameters: {'month': month.toString()},
        ).toString();

  /// The address of account [id] showing [invoice] (none for [open]).
  static String location(String id, YearMonth invoice, YearMonth open) =>
      invoice == open
      ? AppRoutes.account(id)
      : Uri(
          path: AppRoutes.account(id),
          queryParameters: {'invoice': invoice.toString()},
        ).toString();

  @override
  ConsumerState<AccountDetailPage> createState() => _AccountDetailPageState();
}

/// The account page's actions that send a request; the running one's
/// button spins.
enum _DetailAction { archive, delete }

class _AccountDetailPageState extends ConsumerState<AccountDetailPage> {
  _DetailAction? _running;

  final ScrollController _scroll = ScrollController();
  late final FeedPager _pager;

  /// The entries the statement shows, for the pager.
  TransactionsQuery? _statement;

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

  void _loadMore() {
    if (_statement case final query?) {
      unawaited(ref.read(transactionsFeedProvider(query).notifier).loadMore());
    }
  }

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

  void _failed(ApiException error) => _toast(
    _l10n.accountDetailActionFailed,
    description: switch (error) {
      ApiProblemException(code: ProblemCode.usedByRecurrence) =>
        _l10n.accountUsedByRecurrence,
      ApiProblemException(code: ProblemCode.accountInUse) =>
        _l10n.accountInUseTitle,
      _ => _l10n.apiError(error).message,
    },
    destructive: true,
  );

  Future<void> _run(_DetailAction which, Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _running = which);
    try {
      await action();
    } on ApiException catch (e) {
      _failed(e);
    } finally {
      if (mounted) setState(() => _running = null);
    }
  }

  Future<void> _archive(Account account, {required bool archived}) =>
      _run(_DetailAction.archive, () async {
        await ref
            .read(accountWritesProvider)
            .archive(account.id, archived: archived);
        _toast(
          archived
              ? _l10n.accountDetailArchivedToast
              : _l10n.accountDetailUnarchivedToast,
        );
      });

  Future<void> _delete(Account account) async {
    final l10n = _l10n;
    final confirmed = await showMonthraConfirm(
      context,
      title: l10n.accountDeleteTitle,
      description: l10n.accountDeleteMessage,
      confirmLabel: l10n.accountDetailDelete,
      cancelLabel: l10n.appCancel,
      barrierLabel: l10n.appClose,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await _run(_DetailAction.delete, () async {
      try {
        await ref.read(accountWritesProvider).delete(account.id);
      } on ApiProblemException catch (e) {
        if (e.code != ProblemCode.accountInUse || account.archived) rethrow;
        if (!mounted) return;
        // It holds history: offer to archive it instead. Nothing runs while
        // the question waits, so no button spins.
        setState(() => _running = null);
        final archive = await showMonthraConfirm(
          context,
          title: l10n.accountInUseTitle,
          description: l10n.accountInUseMessage,
          confirmLabel: l10n.accountDetailArchive,
          cancelLabel: l10n.appCancel,
          barrierLabel: l10n.appClose,
        );
        if (!archive || !mounted) return;
        setState(() => _running = _DetailAction.archive);
        await ref
            .read(accountWritesProvider)
            .archive(account.id, archived: true);
        _toast(l10n.accountDetailArchivedToast);
        return;
      }
      _toast(l10n.accountDeletedToast);
      if (mounted) context.go(AppRoutes.accounts);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(accountsProvider);
    final accounts = state.value;
    final back = MonthraPageBack(
      label: l10n.accountsTitle,
      onPressed: () => context.go(AppRoutes.accounts),
    );
    if (accounts == null) {
      return MonthraPage(
        title: l10n.accountsTitle,
        back: back,
        child: switch (state) {
          AsyncError(:final error) => ErrorState(
            title: l10n.accountsLoadError,
            message: error is ApiException
                ? l10n.apiError(error).message
                : null,
            onRetry: () => ref.invalidate(accountsProvider),
            retryLabel: l10n.appRetry,
          ),
          _ => const AccountsSkeleton(),
        },
      );
    }
    final account = accounts.where((a) => a.id == widget.id).firstOrNull;
    if (account == null) {
      return MonthraPage(
        title: l10n.accountNotFoundTitle,
        back: back,
        child: EmptyState(
          icon: LucideIcons.searchX300,
          title: l10n.accountNotFoundTitle,
          message: l10n.accountNotFoundMessage,
          action: MonthraTapTarget(
            child: ShadButton.outline(
              onPressed: back.onPressed,
              child: ButtonLabel(l10n.accountBackToAccounts),
            ),
          ),
        ),
      );
    }
    final narrow = context.monthraBreakpoint == MonthraBreakpoint.mobile;
    final gap = narrow ? MonthraSpacing.x6 : MonthraSpacing.x8;
    final card = account.isCard ? account.card : null;
    final today = ref.watch(clockProvider)();
    final current = YearMonth.of(today);
    final open = card?.invoiceFor(today);
    final focus = widget.invoice ?? open;
    final month = widget.month ?? current;
    final statement = focus != null
        ? TransactionsQuery(month: focus, accountId: account.id, invoice: focus)
        : TransactionsQuery(month: month, accountId: account.id);
    _statement = statement;
    final Widget entries;
    if (focus != null) {
      entries = AccountStatement(
        key: const ValueKey('invoice-entries'),
        account: account,
        query: statement,
        title: l10n.invoiceEntriesTitle,
        emptyTitle: l10n.invoiceEntriesEmptyTitle,
        emptyMessage: l10n.invoiceEntriesEmptyMessage,
        onLoadMore: _loadMore,
        onFill: _pager.fill,
      );
    } else {
      entries = AccountStatement(
        key: const ValueKey('statement'),
        account: account,
        query: statement,
        title: l10n.accountStatementTitle,
        emptyTitle: l10n.transactionsEmptyTitle(
          DisplayFormat.of(context).month(month),
        ),
        emptyMessage: l10n.accountStatementEmptyMessage,
        onLoadMore: _loadMore,
        onFill: _pager.fill,
        showBalances: true,
        offerNew: true,
        header: Align(
          // Pinned like the invoices': the arrows never move.
          alignment:
              MonthSwitcher.defaultAnchor(context) == MonthSwitcherAnchor.end
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: MonthSwitcher(
            month: month,
            current: current,
            onChanged: (m) => context.go(
              AccountDetailPage.monthLocation(account.id, m, current),
            ),
            labels: (
              previous: l10n.dashboardPreviousMonth,
              next: l10n.dashboardNextMonth,
              current: l10n.dashboardThisMonth,
            ),
          ),
        ),
      );
    }
    return MonthraPage.slivers(
      title: account.name,
      controller: _scroll,
      description:
          '${accountTypeLabel(l10n, account.type)} · ${account.currency.code}',
      back: back,
      actions: [
        MonthraTapTarget(
          child: ShadButton.outline(
            enabled: !_busy,
            onPressed: () =>
                unawaited(showAccountForm(context, account: account)),
            leading: const Icon(LucideIcons.pencil300),
            child: ButtonLabel(l10n.accountDetailEdit),
          ),
        ),
        MonthraTapTarget(
          child: ShadButton.outline(
            enabled: !_busy,
            onPressed: () =>
                unawaited(_archive(account, archived: !account.archived)),
            leading: ButtonIcon(
              account.archived
                  ? LucideIcons.archiveRestore300
                  : LucideIcons.archive300,
              busy: _running == _DetailAction.archive,
            ),
            child: ButtonLabel(
              account.archived
                  ? l10n.accountDetailUnarchive
                  : l10n.accountDetailArchive,
            ),
          ),
        ),
        MonthraTapTarget(
          child: ShadButton.ghost(
            enabled: !_busy,
            onPressed: () => unawaited(_delete(account)),
            foregroundColor: ShadTheme.of(context).colorScheme.destructive,
            hoverForegroundColor: ShadTheme.of(context).colorScheme.destructive,
            leading: ButtonIcon(
              LucideIcons.trash2300,
              busy: _running == _DetailAction.delete,
            ),
            child: ButtonLabel(l10n.accountDetailDelete),
          ),
        ),
      ],
      slivers: [
        SliverBlock(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (account.archived) ...[
                FormAlert(
                  message: l10n.accountDetailArchivedNotice,
                  icon: LucideIcons.archive300,
                ),
                SizedBox(height: gap),
              ],
              _BalanceCard(account: account),
              SizedBox(height: gap),
              if (card != null && focus != null) ...[
                _LimitCard(account: account, card: card),
                SizedBox(height: gap),
              ],
            ],
          ),
        ),
        if (open != null && focus != null)
          _InvoicesCard(
            account: account,
            focus: focus,
            open: open,
            entries: entries,
            gap: gap,
          )
        else
          entries,
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const new({required this.account});

  final Account account;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final l10n = context.l10n;
    final format = DisplayFormat.of(context);
    // The page's first block, right under its title: no line above.
    return MonthraSection(
      divider: false,
      child: Row(
        children: [
          AccountTypeIcon(account.type),
          const SizedBox(width: MonthraSpacing.x4),
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.accountDetailBalance,
                    style: theme.textTheme.small.copyWith(
                      color: theme.colorScheme.mutedForeground,
                    ),
                  ),
                  const SizedBox(height: MonthraSpacing.x1),
                  AmountText(
                    account.balance,
                    currency: account.currency,
                    size: AmountSize.title,
                  ),
                  if (account.projectedBalance != account.balance) ...[
                    const SizedBox(height: MonthraSpacing.x1),
                    Text(
                      l10n.accountDetailProjected(
                        format.money(
                          account.projectedBalance,
                          account.currency,
                        ),
                      ),
                      style: theme.textTheme.small.copyWith(
                        color: theme.colorScheme.mutedForeground,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A card's limit, how much of it the debt (installments to come
/// included) takes, and its closing and due days.
class _LimitCard extends StatelessWidget {
  const new({required this.account, required this.card});

  final Account account;
  final CardSettings card;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final format = DisplayFormat.of(context);
    final limit = card.limit;
    final available = account.availableLimit;
    final muted = theme.textTheme.small.copyWith(color: scheme.mutedForeground);
    String money(int minor) => format.money(minor, account.currency);
    return MonthraSection(
      title: MergeSemantics(
        child: Row(
          children: [
            Expanded(child: Text(l10n.accountCardLimit)),
            if (limit != null) ...[
              const SizedBox(width: MonthraSpacing.x3),
              AmountText(
                limit,
                currency: account.currency,
                alignment: AlignmentDirectional.centerEnd,
              ),
            ],
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (limit == null || available == null)
            Text(l10n.accountCardNoLimit, style: muted)
          else ...[
            UsageBar(
              used: limit == 0 ? 1 : account.cardDebt / limit,
              color: available < 0 ? scheme.destructive : scheme.expense,
            ),
            const SizedBox(height: MonthraSpacing.x2),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: MonthraSpacing.x3,
              runSpacing: MonthraSpacing.x1,
              children: [
                Text(
                  l10n.accountCardUsed(money(account.cardDebt)),
                  style: muted,
                ),
                Text(
                  available < 0
                      ? l10n.accountCardOverLimit(money(-available))
                      : l10n.accountsCardAvailable(money(available)),
                  style: muted.copyWith(
                    color: available < 0
                        ? scheme.destructive
                        : scheme.foreground,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: MonthraSpacing.x3),
          Text(
            l10n.accountCardCycle(card.closingDay, card.dueDay),
            style: muted,
          ),
        ],
      ),
    );
  }
}

/// A card's invoices: the one in focus in full (and "Pay invoice" while
/// something is left to pay), its [entries], then the months around it
/// (five before, six after) in a list. One request per stretch of months;
/// while another stretch loads, the last one stays, dimmed.
class _InvoicesCard extends ConsumerStatefulWidget {
  const new({
    required this.account,
    required this.focus,
    required this.open,
    required this.entries,
    required this.gap,
  });

  final Account account;

  /// The invoice shown; [open] is the one open today.
  final YearMonth focus;
  final YearMonth open;

  /// The focused invoice's entries, a sliver.
  final Widget entries;

  /// The space between sections.
  final double gap;

  @override
  ConsumerState<_InvoicesCard> createState() => _InvoicesCardState();
}

class _InvoicesCardState extends ConsumerState<_InvoicesCard> {
  List<Invoice>? _shown;

  static YearMonth _clamp(YearMonth m) => m < YearMonth.min
      ? YearMonth.min
      : (m > YearMonth.max ? YearMonth.max : m);

  /// Whether [invoice] can still be paid: something is left of an open,
  /// closed or overdue invoice of a card in use.
  bool _payable(Invoice invoice) =>
      !widget.account.archived &&
      invoice.remaining > 0 &&
      const {
        InvoiceStatus.open,
        InvoiceStatus.closed,
        InvoiceStatus.overdue,
      }.contains(invoice.status);

  void _pay(Invoice invoice) => unawaited(
    showTransactionForm(
      context,
      preset: TransactionPreset(
        kind: TransactionKind.transfer,
        toAccountId: widget.account.id,
        amount: invoice.remaining,
        toInvoiceMonth: invoice.month,
      ),
    ),
  );

  /// While another stretch loads: [child] dimmed, out of reach and read
  /// as loading.
  Widget _dimmed(
    BuildContext context, {
    required bool waiting,
    required Widget child,
  }) => Semantics(
    container: true,
    label: waiting ? context.l10n.invoicesLoading : null,
    liveRegion: waiting,
    child: ExcludeSemantics(
      excluding: waiting,
      child: IgnorePointer(
        ignoring: waiting,
        child: AnimatedOpacity(
          opacity: waiting ? 0.5 : 1,
          duration: MonthraMotion.of(context, MonthraMotion.fast),
          curve: MonthraMotion.curve,
          child: child,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final focus = widget.focus;
    final from = _clamp(focus.addMonths(-5));
    final to = _clamp(focus.addMonths(6));
    final provider = invoicesProvider(widget.account.id, from, to);
    final state = ref.watch(provider);
    final invoices = state.value;
    if (invoices != null) _shown = invoices;
    final shown = invoices ?? (state.isLoading ? _shown : null);
    final waiting = invoices == null;
    void go(YearMonth month) => context.go(
      AccountDetailPage.location(widget.account.id, month, widget.open),
    );

    final Widget body;
    Widget? others;
    final focused = shown?.where((i) => i.month == focus).firstOrNull;
    // The same query as the invoice's entries, so one read serves both.
    final projected = ref.watch(
      scheduledEntriesProvider(
        TransactionsQuery(
          month: focus,
          accountId: widget.account.id,
          invoice: focus,
        ),
      ),
    );
    if (shown != null && (focused != null || waiting)) {
      body = _dimmed(
        context,
        waiting: waiting,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (focused != null)
              InvoiceSummary(
                invoice: focused,
                scheduled: projectedCharges(
                  projected.value ?? const [],
                  widget.account.id,
                  focus,
                ),
              ),
            if (focused != null && _payable(focused)) ...[
              const SizedBox(height: MonthraSpacing.x4),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: MonthraTapTarget(
                  child: ShadButton(
                    onPressed: () => _pay(focused),
                    leading: const Icon(LucideIcons.banknote300),
                    child: ButtonLabel(l10n.invoicePay),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
      others = _dimmed(
        context,
        waiting: waiting,
        child: InvoiceList(invoices: shown, selected: focus, onSelected: go),
      );
    } else if (state case AsyncError(:final error)) {
      body = ErrorState(
        title: l10n.invoicesLoadError,
        message: error is ApiException ? l10n.apiError(error).message : null,
        onRetry: () => ref.invalidate(provider),
        retryLabel: l10n.appRetry,
      );
    } else {
      body = Semantics(
        container: true,
        liveRegion: true,
        label: l10n.invoicesLoading,
        child: const ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Skeleton(width: 200),
              SizedBox(height: MonthraSpacing.x4),
              Skeleton(height: 160),
            ],
          ),
        ),
      );
    }
    return SliverMainAxisGroup(
      slivers: [
        SliverBlock(
          child: Padding(
            padding: EdgeInsets.only(bottom: widget.gap),
            child: MonthraSection(
              title: Text(l10n.invoicesTitle),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    // Pinned like the dashboard's: the arrows never move.
                    alignment:
                        MonthSwitcher.defaultAnchor(context) ==
                            MonthSwitcherAnchor.end
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.centerStart,
                    child: MonthSwitcher(
                      month: focus,
                      current: widget.open,
                      onChanged: go,
                      labels: (
                        previous: l10n.invoicesPrevious,
                        next: l10n.invoicesNext,
                        current: l10n.invoicesOpen,
                      ),
                    ),
                  ),
                  const SizedBox(height: MonthraSpacing.x4),
                  body,
                ],
              ),
            ),
          ),
        ),
        widget.entries,
        if (others != null)
          SliverBlock(
            child: Padding(
              padding: EdgeInsets.only(top: widget.gap),
              child: MonthraSection(
                title: Text(l10n.invoicesAround),
                child: others,
              ),
            ),
          ),
      ],
    );
  }
}
