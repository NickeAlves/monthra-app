import 'dart:async';

import 'package:monthra/core/dates/year_month.dart';

import 'fake_api.dart';
import 'finance_fixtures.dart';
import 'recurrence_store.dart';
import 'transaction_store.dart';

/// A budget as kept by [BudgetStore] (what is stored, before the month's
/// figures are added).
Map<String, Object?> budgetJson({
  required String id,
  required String categoryId,
  required int limit,
  String month = '2026-11',
  String currency = 'BRL',
  int warnAt = 80,
}) => {
  'id': id,
  'categoryId': categoryId,
  'month': month,
  'currency': currency,
  'limit': limit,
  'warnAt': warnAt,
};

/// The demo person's budgets for [testMonth], against [demoTransactions]:
/// groceries ok (R$ 456,78 of R$ 1.000,00), housing ok under its 90%
/// warning (R$ 2.500,00 of R$ 3.000,00), dining near its limit
/// (R$ 129,90 of R$ 150,00), leisure over it (the TV's R$ 120,00 of
/// R$ 100,00) and subscriptions in dollars (nothing spent).
List<Map<String, Object?>> demoBudgets() => [
  budgetJson(id: 'b-groceries', categoryId: 'cat-groceries', limit: 100000),
  budgetJson(
    id: 'b-housing',
    categoryId: 'cat-housing',
    limit: 300000,
    warnAt: 90,
  ),
  budgetJson(id: 'b-dining', categoryId: 'cat-dining', limit: 15000),
  budgetJson(id: 'b-leisure', categoryId: 'cat-leisure', limit: 10000),
  budgetJson(
    id: 'b-subscriptions',
    categoryId: 'cat-subscriptions',
    currency: 'USD',
    limit: 5000,
  ),
];

/// The budget routes of a fake API, on a list it keeps ([items], stored
/// fields only). Each answer adds the month's figures as the server does:
/// `spent` from [transactions] (expenses of the category in the budget's
/// currency dated in the month), `scheduled` from [recurrences] (what
/// they will still record in it), `remaining`, and the status (`warning`
/// from ceil(limit × warnAt / 100), `exceeded` past the limit). A month
/// after the reader's (`asOf`) is a projection of the reader's month's
/// budgets, without ids. Creation takes the reader's month or an earlier
/// one, one budget per category and month (`409 budget_exists`); changes
/// take `limit` and `warnAt` only (anything else is a `400`).
final class BudgetStore {
  new({
    required this.categories,
    required this.transactions,
    required this.recurrences,
    List<Map<String, Object?>>? items,
  }) : items = items ?? [];

  final List<Map<String, Object?>> Function() categories;
  final TransactionStore transactions;
  final RecurrenceStore recurrences;
  List<Map<String, Object?>> items;

  int _next = 1;

  final List<Completer<void>> _listGates = [];

  /// The next `GET /budgets` waits until the returned completer completes.
  Completer<void> holdList() {
    final gate = Completer<void>();
    _listGates.add(gate);
    return gate;
  }

  /// A category's deletion takes its budgets in every month.
  void removeCategory(String id) {
    items = [
      for (final b in items)
        if (b['categoryId'] != id) b,
    ];
  }

  static Reply _invalid(String field, String code) => Reply.problem(
    422,
    'validation_failed',
    errors: [
      {'field': field, 'code': code},
    ],
  );

  static const int _maxAmount = 10000000000000;

  DateTime _today(Map<String, String> query) => switch (query['asOf']) {
    final String day => DateTime.parse(day),
    null => DateTime(testNow.year, testNow.month, testNow.day),
  };

  Map<String, Object?>? _find(String id) {
    for (final b in items) {
      if (b['id'] == id) return b;
    }
    return null;
  }

  int _spent(Map<String, Object?> b, YearMonth month) {
    final from = civilDate(month.firstDay);
    final to = civilDate(month.day(month.length));
    var sum = 0;
    for (final t in transactions.items) {
      final date = t['date']! as String;
      if (t['kind'] == 'expense' &&
          t['categoryId'] == b['categoryId'] &&
          t['currency'] == b['currency'] &&
          date.compareTo(from) >= 0 &&
          date.compareTo(to) <= 0) {
        sum += t['amount']! as int;
      }
    }
    return sum;
  }

  int _scheduled(Map<String, Object?> b, YearMonth month, DateTime today) {
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final start = month.firstDay.isAfter(tomorrow) ? month.firstDay : tomorrow;
    final end = month.day(month.length);
    if (start.isAfter(end)) return 0;
    var sum = 0;
    for (final o in recurrences.occurrencesBetween(start, end)) {
      if (o['kind'] == 'expense' &&
          o['categoryId'] == b['categoryId'] &&
          o['currency'] == b['currency']) {
        sum += o['amount']! as int;
      }
    }
    return sum;
  }

  /// [b] in [month] as the API answers it.
  Map<String, Object?> _shown(
    Map<String, Object?> b,
    YearMonth month,
    DateTime today, {
    bool projected = false,
  }) {
    final limit = b['limit']! as int;
    final warnAt = b['warnAt']! as int;
    final spent = _spent(b, month);
    final warnFrom = (limit * warnAt + 99) ~/ 100;
    return {
      'id': projected ? null : b['id'],
      'categoryId': b['categoryId'],
      'month': month.toString(),
      'currency': b['currency'],
      'limit': limit,
      'warnAt': warnAt,
      'spent': spent,
      'scheduled': _scheduled(b, month, today),
      'remaining': limit - spent,
      'status': spent > limit
          ? 'exceeded'
          : spent >= warnFrom
          ? 'warning'
          : 'ok',
      'createdAt': '2026-11-01T12:00:00Z',
      'updatedAt': '2026-11-01T12:00:00Z',
    };
  }

  Reply _month(Map<String, String> query, DateTime today) {
    final current = YearMonth.of(today);
    final month = YearMonth.tryParse(query['month']) ?? current;
    final projected = month > current;
    final source = projected ? current : month;
    final shown = [
      for (final b in items)
        if (b['month'] == source.toString())
          _shown(b, month, today, projected: projected),
    ];
    final totals = <String, Map<String, Object?>>{};
    for (final b in shown) {
      final t = totals[b['currency']! as String] ??= {
        'currency': b['currency'],
        'limit': 0,
        'spent': 0,
        'scheduled': 0,
        'remaining': 0,
      };
      for (final key in const ['limit', 'spent', 'scheduled', 'remaining']) {
        t[key] = (t[key]! as int) + (b[key]! as int);
      }
    }
    final codes = totals.keys.toList()..sort();
    return Reply.json({
      'month': month.toString(),
      'projected': projected,
      'budgets': shown,
      'totals': [for (final code in codes) totals[code]],
    });
  }

  Reply? _checkAmounts(Map<String, Object?> body) {
    if (body.containsKey('limit')) {
      final limit = body['limit'];
      if (limit is! int || limit < 1 || limit > _maxAmount) {
        return _invalid('limit', 'out_of_range');
      }
    }
    if (body['warnAt'] case final Object warnAt) {
      if (warnAt is! int || warnAt < 1 || warnAt > 100) {
        return _invalid('warnAt', 'out_of_range');
      }
    }
    return null;
  }

  Reply _create(Map<String, Object?> body, DateTime today) {
    final current = YearMonth.of(today);
    final categoryId = body['categoryId'] as String?;
    if (categoryId == null || categoryId.isEmpty) {
      return _invalid('categoryId', 'required');
    }
    final month = switch (body['month']) {
      final String m when m.isNotEmpty => YearMonth.tryParse(m),
      _ => current,
    };
    if (month == null) return _invalid('month', 'invalid');
    if (month > current) return _invalid('month', 'out_of_range');
    final currency = body['currency'] as String?;
    if (currency == null) return _invalid('currency', 'required');
    if (!const {'BRL', 'USD', 'EUR'}.contains(currency)) {
      return _invalid('currency', 'invalid');
    }
    if (!body.containsKey('limit')) return _invalid('limit', 'out_of_range');
    if (_checkAmounts(body) case final refused?) return refused;
    final category = categories()
        .where((c) => c['id'] == categoryId)
        .firstOrNull;
    if (category == null) return _invalid('categoryId', 'invalid');
    if (category['kind'] != 'expense') {
      return _invalid('categoryId', 'kind_mismatch');
    }
    if (items.any(
      (b) => b['categoryId'] == categoryId && b['month'] == month.toString(),
    )) {
      return Reply.problem(409, 'budget_exists');
    }
    final item = budgetJson(
      id: 'b-new-${_next++}',
      categoryId: categoryId,
      month: month.toString(),
      currency: currency,
      limit: body['limit']! as int,
      warnAt: (body['warnAt'] as int?) ?? 80,
    );
    items = [...items, item];
    return Reply.json(_shown(item, month, today), status: 201);
  }

  Reply _update(String id, Map<String, Object?> body, DateTime today) {
    if (body.keys.any((k) => k != 'limit' && k != 'warnAt')) {
      return Reply.problem(400, 'bad_request');
    }
    final current = _find(id);
    if (current == null) return Reply.problem(404, 'not_found');
    if (_checkAmounts(body) case final refused?) return refused;
    final next = {
      ...current,
      if (body['limit'] case final int limit) 'limit': limit,
      if (body['warnAt'] case final int warnAt) 'warnAt': warnAt,
    };
    items = [
      for (final b in items)
        if (b['id'] == id) next else b,
    ];
    return Reply.json(
      _shown(next, YearMonth.parse(next['month']! as String), today),
    );
  }

  /// Routes `/api/v1/budgets...`; null for a path it does not know.
  Future<Reply?> handle(SentRequest r, Map<String, Object?> body) async {
    const root = '/api/v1/budgets';
    if (!r.path.startsWith(root)) return null;
    final rest = r.path.substring(root.length);
    final today = _today(r.query);
    switch ((r.method, rest)) {
      case ('GET', ''):
        if (_listGates.isNotEmpty) await _listGates.removeAt(0).future;
        return _month(r.query, today);
      case ('POST', ''):
        return _create(body, today);
      case ('PATCH', final path) when path.startsWith('/'):
        return _update(Uri.decodeComponent(path.substring(1)), body, today);
      case ('DELETE', final path) when path.startsWith('/'):
        final item = _find(Uri.decodeComponent(path.substring(1)));
        if (item == null) return Reply.problem(404, 'not_found');
        items = [...items]..remove(item);
        return const Reply(204);
    }
    return null;
  }
}
