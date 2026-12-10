import 'dart:async';

import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/features/accounts/data/models/account.dart';
import 'package:monthra/features/accounts/domain/card_cycle.dart';
import 'package:monthra/features/recurrences/data/models/recurrence.dart';
import 'package:monthra/features/recurrences/domain/recurrence_rule.dart';

import 'fake_api.dart';
import 'finance_fixtures.dart';
import 'transaction_store.dart';

/// A recurrence as `GET /recurrences` lists it.
Map<String, Object?> recurrenceJson({
  required String id,
  required String kind,
  required String accountId,
  required int amount,
  required String frequency,
  required String startDate,
  String currency = 'BRL',
  String? categoryId,
  String? toAccountId,
  String? toCurrency,
  int? toAmount,
  String description = '',
  List<String> tags = const [],
  int interval = 1,
  String? endDate,
  String? nextDate,
  String? lastDate,
}) => {
  'id': id,
  'kind': kind,
  'accountId': accountId,
  'currency': currency,
  'categoryId': categoryId,
  'toAccountId': toAccountId,
  'toCurrency': toCurrency,
  'amount': amount,
  'toAmount': toAmount,
  'description': description,
  'tags': tags,
  'frequency': frequency,
  'interval': interval,
  'startDate': startDate,
  'endDate': endDate,
  'nextDate': nextDate,
  'lastDate': lastDate,
  'source': 'manual',
  'createdAt': '2026-06-01T12:00:00Z',
  'updatedAt': '2026-06-01T12:00:00Z',
};

/// The demo person's recurrences on [testNow] ([demoAccounts],
/// [demoCategories]): the salary and the rent (monthly, running since
/// June), the streaming of `t-stream` (`r-stream`), a cloud plan in
/// dollars, a transfer to savings every Friday, a course on the card that
/// starts in December (nothing created yet) and a magazine that ended in
/// August.
List<Map<String, Object?>> demoRecurrences() => [
  recurrenceJson(
    id: 'r-salary',
    kind: 'income',
    accountId: 'acc-checking',
    categoryId: 'cat-salary',
    amount: 850000,
    description: 'Salário',
    frequency: 'monthly',
    startDate: '2026-06-05',
    lastDate: '2026-11-05',
    nextDate: '2026-12-05',
  ),
  recurrenceJson(
    id: 'r-rent',
    kind: 'expense',
    accountId: 'acc-checking',
    categoryId: 'cat-housing',
    amount: 250000,
    description: 'Aluguel',
    tags: ['casa'],
    frequency: 'monthly',
    startDate: '2026-06-10',
    lastDate: '2026-11-10',
    nextDate: '2026-12-10',
  ),
  recurrenceJson(
    id: 'r-stream',
    kind: 'expense',
    accountId: 'acc-checking',
    categoryId: 'cat-subscriptions',
    amount: 3990,
    description: 'Streaming',
    frequency: 'monthly',
    startDate: '2026-09-12',
    lastDate: '2026-11-12',
    nextDate: '2026-12-12',
  ),
  recurrenceJson(
    id: 'r-cloud',
    kind: 'expense',
    accountId: 'acc-usd',
    currency: 'USD',
    categoryId: 'cat-subscriptions',
    amount: 1500,
    description: 'Nuvem',
    frequency: 'monthly',
    startDate: '2026-03-20',
    lastDate: '2026-11-20',
    nextDate: '2026-12-20',
  ),
  recurrenceJson(
    id: 'r-savings',
    kind: 'transfer',
    accountId: 'acc-checking',
    toAccountId: 'acc-savings',
    toCurrency: 'BRL',
    amount: 50000,
    toAmount: 50000,
    frequency: 'weekly',
    startDate: '2026-10-02',
    lastDate: '2026-11-20',
    nextDate: '2026-11-27',
  ),
  recurrenceJson(
    id: 'r-course',
    kind: 'expense',
    accountId: 'acc-card',
    categoryId: 'cat-leisure',
    amount: 19000,
    description: 'Curso de inglês',
    frequency: 'monthly',
    startDate: '2026-12-01',
    endDate: '2027-05-01',
    nextDate: '2026-12-01',
  ),
  recurrenceJson(
    id: 'r-magazine',
    kind: 'expense',
    accountId: 'acc-checking',
    categoryId: 'cat-leisure',
    amount: 2990,
    description: 'Revista',
    frequency: 'monthly',
    startDate: '2026-01-15',
    endDate: '2026-08-15',
    lastDate: '2026-08-15',
  ),
];

/// The recurrence routes of a fake API, on a list it keeps ([items]):
/// list and create (each answer first creates the occurrences due by
/// `asOf` in [transactions], linked back with `recurrence`), change
/// (`startDate` after the last occurrence, an end not before the start, a
/// recurrence brought back on open accounts only, the next day computed
/// again when the rule changes, as the server does), delete (the
/// occurrences stay) and the upcoming occurrences. Past [max] a creation
/// is `409 limit_reached`. [accounts] gives currencies and card cycles.
final class RecurrenceStore {
  new({
    required this.accounts,
    required this.transactions,
    List<Map<String, Object?>>? items,
  }) : items = items ?? demoRecurrences();

  final List<Map<String, Object?>> Function() accounts;
  final TransactionStore transactions;
  List<Map<String, Object?>> items;

  /// How many recurrences a person may hold, ended ones included.
  int max = RecurrenceLimits.maxRecurrences;

  int _next = 1;

  final List<Completer<void>> _listGates = [];

  /// The next `GET /recurrences` waits until the returned completer
  /// completes.
  Completer<void> holdList() {
    final gate = Completer<void>();
    _listGates.add(gate);
    return gate;
  }

  final List<Completer<void>> _upcomingGates = [];

  /// The next `GET /recurrences/upcoming` waits until the returned
  /// completer completes.
  Completer<void> holdUpcoming() {
    final gate = Completer<void>();
    _upcomingGates.add(gate);
    return gate;
  }

  static Reply _invalid(String field, String code) => Reply.problem(
    422,
    'validation_failed',
    errors: [
      {'field': field, 'code': code},
    ],
  );

  Map<String, Object?>? _account(Object? id) {
    for (final a in accounts()) {
      if (a['id'] == id) return a;
    }
    return null;
  }

  static CardSettings? _card(Map<String, Object?>? account) {
    final card = account?['card'];
    return account?['type'] == 'credit_card' && card is Map<String, Object?>
        ? CardSettings.fromJson(card)
        : null;
  }

  Map<String, Object?>? _find(String id) {
    for (final r in items) {
      if (r['id'] == id) return r;
    }
    return null;
  }

  static DateTime? _day(Object? value) =>
      value is String && value.isNotEmpty ? parseCivilDate(value) : null;

  static RecurrenceRule _rule(Map<String, Object?> r) => RecurrenceRule(
    frequency: RecurrenceFrequency.values.byName(r['frequency']! as String),
    interval: r['interval']! as int,
    start: _day(r['startDate'])!,
    end: _day(r['endDate']),
  );

  static DateTime _plus(DateTime day, int days) =>
      DateTime(day.year, day.month, day.day + days);

  DateTime _today(Map<String, String> query) =>
      _day(query['asOf']) ?? DateTime(testNow.year, testNow.month, testNow.day);

  /// Routes `/api/v1/recurrences...`; null for a path it does not know.
  Future<Reply?> handle(SentRequest r, Map<String, Object?> body) async {
    const root = '/api/v1/recurrences';
    if (!r.path.startsWith(root)) return null;
    final rest = r.path.substring(root.length);
    final today = _today(r.query);
    switch ((r.method, rest)) {
      case ('GET', ''):
        if (_listGates.isNotEmpty) await _listGates.removeAt(0).future;
        for (final item in items) {
          _materialize(item, today);
        }
        return Reply.json({'recurrences': items});
      case ('POST', ''):
        return _create(body, today);
      case ('GET', '/upcoming'):
        if (_upcomingGates.isNotEmpty) {
          await _upcomingGates.removeAt(0).future;
        }
        return _upcoming(r.query, today);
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

  /// Creates [r]'s occurrences due by [today] and moves its next day on.
  void _materialize(Map<String, Object?> r, DateTime today) {
    final rule = _rule(r);
    var next = _day(r['nextDate']);
    while (next != null && !next.isAfter(today)) {
      final date = civilDate(next);
      transactions.items = [
        ...transactions.items,
        _occurrence(r, next, id: 't-${r['id']}-$date'),
      ];
      r['lastDate'] = date;
      next = rule.nextOn(_plus(next, 1));
    }
    r['nextDate'] = next == null ? null : civilDate(next);
  }

  /// [r]'s occurrence on [day]: a transaction (with [id]) or, without one,
  /// an upcoming occurrence.
  Map<String, Object?> _occurrence(
    Map<String, Object?> r,
    DateTime day, {
    String? id,
  }) {
    final date = civilDate(day);
    final invoice = _card(_account(r['accountId']))?.invoiceFor(day);
    final toInvoice = r['kind'] == 'transfer'
        ? _card(_account(r['toAccountId']))?.paymentInvoice(day)
        : null;
    if (id == null) {
      return {
        'recurrenceId': r['id'],
        'date': date,
        'kind': r['kind'],
        'accountId': r['accountId'],
        'currency': r['currency'],
        'categoryId': r['categoryId'],
        'toAccountId': r['toAccountId'],
        'toCurrency': r['toCurrency'],
        'amount': r['amount'],
        'toAmount': r['toAmount'],
        'description': r['description'],
        'tags': r['tags'],
        'invoiceMonth': invoice?.toString(),
        'toInvoiceMonth': toInvoice?.toString(),
      };
    }
    return transactionJson(
      id: id,
      kind: r['kind']! as String,
      accountId: r['accountId']! as String,
      currency: r['currency']! as String,
      categoryId: r['categoryId'] as String?,
      toAccountId: r['toAccountId'] as String?,
      toCurrency: r['toCurrency'] as String?,
      amount: r['amount']! as int,
      toAmount: r['toAmount'] as int?,
      date: date,
      invoiceMonth: invoice?.toString(),
      toInvoiceMonth: toInvoice?.toString(),
      description: r['description']! as String,
      tags: [...(r['tags']! as List).cast<String>()],
      recurrence: {'id': r['id'], 'occurrenceDate': date},
    );
  }

  Reply _create(Map<String, Object?> body, DateTime today) {
    if (items.length >= max) return Reply.problem(409, 'limit_reached');
    final account = _account(body['accountId']);
    if (account == null) return _invalid('accountId', 'invalid');
    if (account['archived'] == true) return _invalid('accountId', 'archived');
    final transfer = body['kind'] == 'transfer';
    final to = transfer ? _account(body['toAccountId']) : null;
    if (transfer && to == null) return _invalid('toAccountId', 'required');
    final interval = (body['interval'] as int?) ?? 1;
    if (interval < 1 || interval > 99) {
      return _invalid('interval', 'out_of_range');
    }
    final start = _day(body['startDate'])!;
    var end = _day(body['endDate']);
    final rule = RecurrenceRule(
      frequency: RecurrenceFrequency.values.byName(
        body['frequency']! as String,
      ),
      interval: interval,
      start: start,
    );
    if (body['count'] case final int count) end = rule.endAfter(count);
    if (end != null && end.isBefore(start)) {
      return _invalid('endDate', 'invalid');
    }
    final item = recurrenceJson(
      id: 'r-new-${_next++}',
      kind: body['kind']! as String,
      accountId: account['id']! as String,
      currency: account['currency']! as String,
      categoryId: transfer ? null : body['categoryId'] as String?,
      toAccountId: to?['id'] as String?,
      toCurrency: to?['currency'] as String?,
      amount: body['amount']! as int,
      toAmount: transfer
          ? (body['toAmount'] as int?) ?? body['amount']! as int
          : null,
      description: (body['description'] as String?) ?? '',
      tags: [...?(body['tags'] as List?)?.cast<String>()],
      frequency: body['frequency']! as String,
      interval: interval,
      startDate: civilDate(start),
      endDate: end == null ? null : civilDate(end),
      nextDate: switch (RecurrenceRule(
        frequency: rule.frequency,
        interval: interval,
        start: start,
        end: end,
      ).nextOn(start)) {
        final next? => civilDate(next),
        null => null,
      },
    );
    _materialize(item, today);
    items = [...items, item];
    return Reply.json(item, status: 201);
  }

  Reply _update(String id, Map<String, Object?> body, DateTime today) {
    final current = _find(id);
    if (current == null) return Reply.problem(404, 'not_found');
    final last = _day(current['lastDate']);
    final next = {...current};
    for (final key in const [
      'accountId',
      'categoryId',
      'toAccountId',
      'amount',
      'toAmount',
      'description',
      'tags',
    ]) {
      if (body.containsKey(key)) next[key] = body[key];
    }
    if (body['accountId'] case final String moved) {
      next['currency'] = _account(moved)?['currency'];
    }
    if (body['toAccountId'] case final String moved) {
      next['toCurrency'] = _account(moved)?['currency'];
    }
    var ruleChanged = false;
    for (final key in const ['frequency', 'interval', 'startDate']) {
      if (body.containsKey(key) && body[key] != current[key]) {
        next[key] = body[key];
        ruleChanged = true;
      }
    }
    if (body.containsKey('endDate') && body['endDate'] != current['endDate']) {
      final end = body['endDate']! as String;
      next['endDate'] = end.isEmpty ? null : end;
      ruleChanged = true;
    }
    final start = _day(next['startDate'])!;
    if (body.containsKey('startDate') && last != null && !start.isAfter(last)) {
      return _invalid('startDate', 'out_of_range');
    }
    final end = _day(next['endDate']);
    if (end != null && end.isBefore(start)) {
      return _invalid('endDate', 'invalid');
    }
    if (ruleChanged) {
      final rule = _rule(next);
      final after = last == null ? start : _plus(last, 1);
      final from = after.isAfter(start) ? after : start;
      final day = rule.nextOn(from);
      next['nextDate'] = day == null ? null : civilDate(day);
    }
    // Brought back: its accounts must be open.
    if (next['nextDate'] != null && current['nextDate'] == null) {
      if (_account(next['accountId'])?['archived'] == true) {
        return _invalid('accountId', 'archived');
      }
    }
    _materialize(next, today);
    items = [
      for (final r in items)
        if (r['id'] == id) next else r,
    ];
    return Reply.json(next);
  }

  Reply _upcoming(Map<String, String> query, DateTime today) {
    final from = _day(query['from']);
    final start = from != null && from.isAfter(today) ? from : today;
    final to = _day(query['to']) ?? _plus(start, 30);
    return Reply.json({
      'occurrences': occurrencesBetween(start, to).take(1000).toList(),
    });
  }

  /// The occurrences not created yet from [start] through [to], earliest
  /// first, as `GET /recurrences/upcoming` lists them.
  List<Map<String, Object?>> occurrencesBetween(DateTime start, DateTime to) {
    final out = <Map<String, Object?>>[];
    for (final r in items) {
      final next = _day(r['nextDate']);
      if (next == null) continue;
      final rule = _rule(r);
      var day = next.isBefore(start) ? rule.nextOn(start) : next;
      while (day != null && !day.isAfter(to)) {
        out.add(_occurrence(r, day));
        day = rule.nextOn(_plus(day, 1));
      }
    }
    return out..sort((a, b) {
      final byDate = (a['date']! as String).compareTo(b['date']! as String);
      return byDate != 0
          ? byDate
          : (a['recurrenceId']! as String).compareTo(
              b['recurrenceId']! as String,
            );
    });
  }
}
