import 'package:flutter/foundation.dart' show immutable;
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/features/investments/data/models/investment.dart';

/// One type's investments within a currency: open ones by value (highest
/// first, then by name), closed positions last.
@immutable
final class PortfolioTypeGroup {
  const new({required this.type, required this.value, required this.items});

  final InvestmentType type;

  /// The open ones' value added up.
  final int value;
  final List<Investment> items;
}

/// One currency's portfolio: the [total] and its type groups in the
/// server's `byType` order (by value), types without value after.
@immutable
final class PortfolioCurrencySection {
  const new({
    required this.currency,
    required this.total,
    required this.groups,
  });

  final Currency currency;
  final InvestmentTotal total;
  final List<PortfolioTypeGroup> groups;

  /// Each type's share of [InvestmentTotal.value] (0 to 1), in [groups]'
  /// order, only the ones with value; empty when nothing is worth
  /// anything.
  List<({InvestmentType type, double share})> get allocation {
    final total = this.total.value;
    if (total <= 0) return const [];
    return [
      for (final g in groups)
        if (g.value > 0) (type: g.type, share: g.value / total),
    ];
  }
}

/// What the investments page shows (pure): the portfolio by currency (the
/// preferred one first, then alphabetical), each by type.
@immutable
final class PortfolioView {
  const new _(this.sections, this.count);

  factory build(Portfolio portfolio, {Currency? preferred}) {
    final byCurrency = <Currency, List<Investment>>{};
    for (final i in portfolio.investments) {
      (byCurrency[i.currency] ??= []).add(i);
    }
    final currencies = byCurrency.keys.toList()
      ..sort((a, b) {
        if (a == preferred) return -1;
        if (b == preferred) return 1;
        return a.code.compareTo(b.code);
      });
    final totals = {for (final t in portfolio.totals) t.currency: t};
    return PortfolioView._([
      for (final currency in currencies)
        _section(
          currency,
          byCurrency[currency]!,
          totals[currency] ?? _sum(currency, byCurrency[currency]!),
        ),
    ], portfolio.investments.length);
  }

  final List<PortfolioCurrencySection> sections;

  /// How many investments there are (the server's cap is 200).
  final int count;

  bool get isEmpty => sections.isEmpty;

  bool get canCreate => count < InvestmentLimits.maxInvestments;

  static PortfolioCurrencySection _section(
    Currency currency,
    List<Investment> items,
    InvestmentTotal total,
  ) {
    final byType = <InvestmentType, List<Investment>>{};
    for (final i in items) {
      (byType[i.type] ??= []).add(i);
    }
    final order = [for (final t in total.byType) t.type];
    final types = byType.keys.toList()
      ..sort((a, b) {
        final ia = order.indexOf(a);
        final ib = order.indexOf(b);
        if (ia != ib) {
          if (ia < 0) return 1;
          if (ib < 0) return -1;
          return ia.compareTo(ib);
        }
        return a.index.compareTo(b.index);
      });
    return PortfolioCurrencySection(
      currency: currency,
      total: total,
      groups: [
        for (final type in types)
          PortfolioTypeGroup(
            type: type,
            value: byType[type]!
                .where((i) => !i.position.isClosed)
                .fold(0, (sum, i) => sum + i.position.value),
            items: _ordered(byType[type]!),
          ),
      ],
    );
  }

  static List<Investment> _ordered(List<Investment> items) =>
      [...items]..sort((a, b) {
        final closed = (a.position.isClosed ? 1 : 0).compareTo(
          b.position.isClosed ? 1 : 0,
        );
        if (closed != 0) return closed;
        final byValue = b.position.value.compareTo(a.position.value);
        if (byValue != 0) return byValue;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });

  static InvestmentTotal _sum(Currency currency, List<Investment> items) {
    var value = 0;
    var invested = 0;
    var contributed = 0;
    var unrealized = 0;
    var realized = 0;
    var income = 0;
    var fees = 0;
    var totalReturn = 0;
    for (final i in items) {
      final p = i.position;
      value += p.value;
      invested += p.invested;
      contributed += p.contributed;
      unrealized += p.unrealizedGain;
      realized += p.realizedGain;
      income += p.income;
      fees += p.fees;
      totalReturn += p.totalReturn;
    }
    return InvestmentTotal(
      currency: currency,
      value: value,
      invested: invested,
      contributed: contributed,
      unrealizedGain: unrealized,
      realizedGain: realized,
      income: income,
      fees: fees,
      totalReturn: totalReturn,
      returnBps: contributed > 0
          ? (totalReturn * 10000 / contributed).round()
          : null,
    );
  }
}
