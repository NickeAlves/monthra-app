import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:monthra/app/routes.dart';
import 'package:monthra/core/dates/clock.dart';
import 'package:monthra/core/design_system/design_system.dart';
import 'package:monthra/core/format/display_format.dart';
import 'package:monthra/core/forms/select_field.dart';
import 'package:monthra/core/money/money_format.dart';
import 'package:monthra/core/network/api_error_text.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/features/accounts/application/accounts_provider.dart';
import 'package:monthra/features/categories/application/categories_provider.dart';
import 'package:monthra/features/categories/data/models/category.dart';
import 'package:monthra/features/investments/application/investments_providers.dart';
import 'package:monthra/features/investments/data/models/investment.dart';
import 'package:monthra/features/investments/presentation/investment_form.dart';
import 'package:monthra/features/investments/presentation/investment_labels.dart';
import 'package:monthra/features/investments/presentation/investments_page.dart';
import 'package:monthra/features/investments/presentation/movement_form.dart';
import 'package:monthra/features/investments/presentation/widgets/movement_row.dart';
import 'package:monthra/features/transactions/presentation/feed_pager.dart';
import 'package:monthra/features/transactions/presentation/widgets/transaction_day_list.dart';
import 'package:monthra/l10n/l10n.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The page of one investment (`/investments/:id`): its position (value,
/// cost, return, and in units the quantity, average price and last
/// quote), then its movements by day, newest first, read in pages as the
/// end comes into view and filtered by type. New movement, "Update quote"
/// (a valuation) and Edit sit in the header; a movement opens its form.
class InvestmentDetailPage extends ConsumerStatefulWidget {
  const new({required this.id, super.key});

  final String id;

  @override
  ConsumerState<InvestmentDetailPage> createState() =>
      _InvestmentDetailPageState();
}

class _InvestmentDetailPageState extends ConsumerState<InvestmentDetailPage> {
  final ScrollController _scroll = ScrollController();
  late final FeedPager _pager;

  /// The movements' type filter; null for every type.
  MovementType? _type;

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

  void _loadMore() => unawaited(
    ref.read(movementsFeedProvider(widget.id, _type).notifier).loadMore(),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(portfolioProvider);
    final back = MonthraPageBack(
      label: l10n.investmentsTitle,
      onPressed: () => context.go(AppRoutes.investments),
    );
    final portfolio = state.value;
    if (portfolio == null) {
      final error = state.error;
      return MonthraPage(
        title: l10n.investmentsTitle,
        back: back,
        child: error != null && !state.isLoading
            ? ErrorState(
                title: l10n.investmentsLoadError,
                message: error is ApiException
                    ? l10n.apiError(error).message
                    : null,
                onRetry: () => ref.invalidate(portfolioProvider),
                retryLabel: l10n.appRetry,
              )
            : const InvestmentsSkeleton(),
      );
    }
    final investment = portfolio.investments
        .where((i) => i.id == widget.id)
        .firstOrNull;
    if (investment == null) {
      return MonthraPage(
        title: l10n.investmentNotFoundTitle,
        back: back,
        child: EmptyState(
          icon: LucideIcons.searchX300,
          title: l10n.investmentNotFoundTitle,
          message: l10n.investmentNotFoundMessage,
          action: MonthraTapTarget(
            child: ShadButton.outline(
              onPressed: back.onPressed,
              child: ButtonLabel(l10n.investmentsTitle),
            ),
          ),
        ),
      );
    }
    final accounts = ref.watch(accountsProvider).value;
    final account = accounts
        ?.where((a) => a.id == investment.accountId)
        .firstOrNull;
    final narrow = context.monthraBreakpoint == MonthraBreakpoint.mobile;
    final gap = narrow ? MonthraSpacing.x6 : MonthraSpacing.x8;
    return MonthraPage(
      title: [investment.name, ?investment.ticker].join(' · '),
      description: [
        investmentTypeLabel(l10n, investment.type),
        investmentModeLabel(l10n, investment.mode),
        investment.currency.code,
        ?account?.name,
      ].join(' · '),
      controller: _scroll,
      back: back,
      actions: [
        MonthraTapTarget(
          child: ShadButton(
            onPressed: () =>
                unawaited(showMovementForm(context, investment: investment)),
            leading: const Icon(LucideIcons.plus300),
            child: ButtonLabel(l10n.movementsNew),
          ),
        ),
        MonthraTapTarget(
          child: ShadButton.outline(
            onPressed: () =>
                unawaited(showInvestmentForm(context, investment: investment)),
            leading: const Icon(LucideIcons.pencil300),
            child: ButtonLabel(l10n.investmentEdit),
          ),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Summary(
            investment: investment,
            onUpdate: () => unawaited(
              showMovementForm(
                context,
                investment: investment,
                type: MovementType.valuation,
              ),
            ),
          ),
          SizedBox(height: gap),
          _Movements(
            investment: investment,
            type: _type,
            onType: (type) => setState(() => _type = type),
            onLoadMore: _loadMore,
            onFill: _pager.fill,
          ),
        ],
      ),
    );
  }
}

/// The position's figures, then the way to record its quote (units) or
/// its value: kept out of the header, which holds two actions at most.
class _Summary extends StatelessWidget {
  const new({required this.investment, required this.onUpdate});

  final Investment investment;
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final format = DisplayFormat.of(context);
    final locale = Localizations.localeOf(context);
    final i = investment;
    final p = i.position;
    final currency = i.currency;
    final quantity = p.quantityValue;
    final average = p.averagePriceValue;
    final price = p.priceValue;
    final valuedOn = p.valuedOn;
    final figure = theme.textTheme.p.copyWith(
      color: scheme.foreground,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    Widget gain(int amount) => Text(
      format.money(amount, currency, sign: MoneySign.always),
      style: figure.copyWith(color: gainColor(scheme, amount)),
    );
    final update = MonthraTapTarget(
      child: ShadButton.outline(
        onPressed: onUpdate,
        leading: const Icon(LucideIcons.refreshCw300),
        child: ButtonLabel(
          i.isUnits ? l10n.investmentUpdateQuote : l10n.investmentUpdateValue,
        ),
      ),
    );
    return MonthraSection(
      divider: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: MonthraSpacing.x8,
            runSpacing: MonthraSpacing.x5,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              InvestmentFact(
                label: l10n.investmentsValue,
                child: AmountText(
                  p.value,
                  currency: currency,
                  size: AmountSize.title,
                ),
              ),
              InvestmentFact(
                label: l10n.investmentsReturn,
                child: Text(
                  returnLine(
                    context,
                    amount: p.totalReturn,
                    currency: currency,
                    bps: p.returnBps,
                  ),
                  style: figure.copyWith(
                    color: gainColor(scheme, p.totalReturn),
                  ),
                ),
              ),
              InvestmentFact(
                label: l10n.investmentsContributed,
                child: AmountText(p.contributed, currency: currency),
              ),
              InvestmentFact(
                label: l10n.investmentInvested,
                child: AmountText(p.invested, currency: currency),
              ),
              if (quantity != null)
                InvestmentFact(
                  label: l10n.investmentQuantity,
                  child: Text(quantity.format(locale), style: figure),
                ),
              if (average != null)
                InvestmentFact(
                  label: l10n.investmentAveragePrice,
                  child: Text(
                    average.formatPrice(currency, locale),
                    style: figure,
                  ),
                ),
              if (i.isUnits)
                InvestmentFact(
                  label: l10n.investmentLastQuote,
                  child: Text(switch ((price, valuedOn)) {
                    (final p?, final d?) => l10n.investmentQuoteOn(
                      p.formatPrice(currency, locale),
                      format.day(d),
                    ),
                    (final p?, null) => p.formatPrice(currency, locale),
                    _ => l10n.investmentNoQuote,
                  }, style: figure),
                )
              else
                InvestmentFact(
                  label: l10n.investmentLastValuation,
                  child: Text(
                    valuedOn == null
                        ? l10n.investmentNoValuation
                        : format.day(valuedOn),
                    style: figure,
                  ),
                ),
              InvestmentFact(
                label: l10n.investmentUnrealizedGain,
                child: gain(p.unrealizedGain),
              ),
              if (p.realizedGain != 0)
                InvestmentFact(
                  label: l10n.investmentRealizedGain,
                  child: gain(p.realizedGain),
                ),
              if (p.income > 0)
                InvestmentFact(
                  label: l10n.investmentsIncome,
                  child: AmountText(p.income, currency: currency),
                ),
              if (p.fees > 0)
                InvestmentFact(
                  label: l10n.investmentFees,
                  child: AmountText(p.fees, currency: currency),
                ),
            ],
          ),
          const SizedBox(height: MonthraSpacing.x6),
          update,
        ],
      ),
    );
  }
}

/// The movements by day, newest first, with the type filter.
class _Movements extends ConsumerWidget {
  const new({
    required this.investment,
    required this.type,
    required this.onType,
    required this.onLoadMore,
    required this.onFill,
  });

  final Investment investment;
  final MovementType? type;
  final ValueChanged<MovementType?> onType;
  final VoidCallback onLoadMore;
  final VoidCallback onFill;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = ShadTheme.of(context);
    final format = DisplayFormat.of(context);
    final muted = theme.textTheme.muted.copyWith(
      color: theme.colorScheme.mutedForeground,
    );
    final feed = ref.watch(movementsFeedProvider(investment.id, type));
    final categories = {
      for (final c in ref.watch(categoriesProvider).value ?? const <Category>[])
        c.id: c,
    };
    final today = ref.watch(clockProvider)();
    final Widget body;
    if (feed.value case final f?) {
      if (f.hasMore && !f.loadingMore && f.moreError == null) onFill();
      if (f.items.isEmpty) {
        body = Text(
          type == null ? l10n.movementsEmpty : l10n.movementsEmptyFiltered,
          style: muted,
        );
      } else {
        final days = <DateTime, List<Movement>>{};
        for (final m in f.items) {
          (days[m.date] ??= []).add(m);
        }
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final MapEntry(key: day, value: items) in days.entries) ...[
              Padding(
                padding: const EdgeInsets.only(
                  top: MonthraSpacing.x4,
                  bottom: MonthraSpacing.x1,
                ),
                child: Semantics(
                  header: true,
                  child: Text(
                    format.weekdayDay(day, withYear: day.year != today.year),
                    style: theme.textTheme.small.copyWith(
                      color: theme.colorScheme.mutedForeground,
                    ),
                  ),
                ),
              ),
              for (final m in items)
                MovementRow(
                  key: ValueKey(m.id),
                  movement: m,
                  investment: investment,
                  category: categories[m.categoryId],
                  onPressed: () => unawaited(
                    showMovementForm(
                      context,
                      investment: investment,
                      movement: m,
                    ),
                  ),
                ),
            ],
            if (f.moreError != null) ...[
              const SizedBox(height: MonthraSpacing.x4),
              Text(l10n.movementsLoadMoreError, style: muted),
            ],
            if (f.moreError != null || f.loadingMore || f.hasMore) ...[
              const SizedBox(height: MonthraSpacing.x4),
              Center(
                child: MonthraTapTarget(
                  child: ShadButton.outline(
                    enabled: !f.loadingMore,
                    onPressed: onLoadMore,
                    child: ButtonLabel(
                      l10n.transactionsLoadMore,
                      busy: f.loadingMore,
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      }
    } else if (feed.error case final error?) {
      body = ErrorState(
        title: l10n.movementsLoadError,
        message: error is ApiException ? l10n.apiError(error).message : null,
        onRetry: () =>
            ref.invalidate(movementsFeedProvider(investment.id, type)),
        retryLabel: l10n.appRetry,
      );
    } else {
      body = TransactionListSkeleton(label: l10n.appLoading);
    }
    return MonthraSection(
      title: Semantics(header: true, child: Text(l10n.movementsTitle)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: ShadForm(
                child: SelectField(
                  id: 'movementType',
                  label: l10n.movementsFilter,
                  none: Text(l10n.movementsFilterAll),
                  choices: [
                    for (final t in MovementType.creatable)
                      (
                        id: t.name,
                        child: SelectChoiceRow(
                          icon: movementTypeIcon(t),
                          text: movementTypeLabel(l10n, t, investment.mode),
                        ),
                      ),
                  ],
                  value: type?.name,
                  onChanged: (id) => onType(
                    MovementType.creatable
                        .where((t) => t.name == id)
                        .firstOrNull,
                  ),
                ),
              ),
            ),
          ),
          body,
        ],
      ),
    );
  }
}
