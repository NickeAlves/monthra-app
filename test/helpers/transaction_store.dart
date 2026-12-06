import 'dart:async';

import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/features/accounts/data/models/account.dart';
import 'package:monthra/features/accounts/domain/card_cycle.dart';

import 'fake_api.dart';
import 'finance_fixtures.dart';

/// A transaction as `GET /transactions` lists it.
Map<String, Object?> transactionJson({
  required String id,
  required String kind,
  required String accountId,
  required int amount,
  required String date,
  String currency = 'BRL',
  String? categoryId,
  String? toAccountId,
  String? toCurrency,
  int? toAmount,
  String? invoiceMonth,
  String? toInvoiceMonth,
  String description = '',
  List<String> tags = const [],
  Map<String, Object?>? installment,
  Map<String, Object?>? recurrence,
  String source = 'manual',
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
  'date': date,
  'invoiceMonth': invoiceMonth,
  'toInvoiceMonth': toInvoiceMonth,
  'description': description,
  'tags': tags,
  'installment': installment,
  'recurrence': recurrence,
  'source': source,
  'createdAt': '2026-11-01T12:00:00Z',
  'updatedAt': '2026-11-01T12:00:00Z',
};

/// The demo person's transactions ([demoAccounts], [demoCategories]): nine
/// in [testMonth] (a salary, rent, groceries, a dinner on the card, a
/// transfer to savings, the 2nd of 3 installments of a TV on the card, a
/// streaming occurrence, a gym fee scheduled after [testNow], dollars
/// changed into reais), and the other installments and a pharmacy in the
/// months around.
List<Map<String, Object?>> demoTransactions() => [
  transactionJson(
    id: 't-salary',
    kind: 'income',
    accountId: 'acc-checking',
    categoryId: 'cat-salary',
    amount: 850000,
    date: '2026-11-05',
    description: 'Salário de novembro',
    tags: ['trabalho'],
  ),
  transactionJson(
    id: 't-rent',
    kind: 'expense',
    accountId: 'acc-checking',
    categoryId: 'cat-housing',
    amount: 250000,
    date: '2026-11-10',
    description: 'Aluguel',
    tags: ['casa'],
  ),
  transactionJson(
    id: 't-stream',
    kind: 'expense',
    accountId: 'acc-checking',
    categoryId: 'cat-subscriptions',
    amount: 3990,
    date: '2026-11-12',
    description: 'Streaming',
    recurrence: {'id': 'r-stream', 'occurrenceDate': '2026-11-12'},
  ),
  transactionJson(
    id: 't-savings',
    kind: 'transfer',
    accountId: 'acc-checking',
    toAccountId: 'acc-savings',
    toCurrency: 'BRL',
    amount: 100000,
    toAmount: 100000,
    date: '2026-11-15',
  ),
  transactionJson(
    id: 't-exchange',
    kind: 'transfer',
    accountId: 'acc-usd',
    currency: 'USD',
    toAccountId: 'acc-checking',
    toCurrency: 'BRL',
    amount: 20000,
    toAmount: 104000,
    date: '2026-11-18',
    description: 'Câmbio',
  ),
  transactionJson(
    id: 't-dinner',
    kind: 'expense',
    accountId: 'acc-card',
    categoryId: 'cat-dining',
    amount: 12990,
    date: '2026-11-21',
    invoiceMonth: '2026-12',
    description: 'Jantar',
  ),
  transactionJson(
    id: 't-market',
    kind: 'expense',
    accountId: 'acc-checking',
    categoryId: 'cat-groceries',
    amount: 45678,
    date: '2026-11-22',
    description: 'Supermercado',
    tags: ['casa', 'mercado'],
  ),
  for (final (n, date, invoice) in const [
    (1, '2026-10-23', '2026-11'),
    (2, '2026-11-23', '2026-12'),
    (3, '2026-12-23', '2027-01'),
  ])
    transactionJson(
      id: 't-tv-$n',
      kind: 'expense',
      accountId: 'acc-card',
      categoryId: 'cat-leisure',
      amount: 12000,
      date: date,
      invoiceMonth: invoice,
      description: 'TV',
      installment: {'groupId': 'g-tv', 'number': n, 'count': 3},
    ),
  transactionJson(
    id: 't-gym',
    kind: 'expense',
    accountId: 'acc-checking',
    categoryId: 'cat-health',
    amount: 15990,
    date: '2026-11-28',
    description: 'Academia',
  ),
  transactionJson(
    id: 't-pharmacy',
    kind: 'expense',
    accountId: 'acc-checking',
    categoryId: 'cat-health',
    amount: 5000,
    date: '2026-10-30',
    description: 'Farmácia',
  ),
];

/// The transaction routes of a fake API, on a list it keeps ([items]):
/// pages of [pageSize] or of `limit` (1 to 100; filters by days, account
/// on either leg, a card's invoice, category, recurrence, kind, tag and
/// text, newest day first), creation (installments split as the server
/// does, card invoices by `CardCycle`), changes and deletions with
/// `?scope=`, and the tags in use. [accounts] gives currencies and card
/// cycles.
final class TransactionStore {
  new({required this.accounts, List<Map<String, Object?>>? items})
    : items = items ?? demoTransactions();

  /// The accounts, as the server keeps them now.
  final List<Map<String, Object?>> Function() accounts;

  List<Map<String, Object?>> items;

  /// A page's size (the server's is 50).
  int pageSize = 50;

  int _next = 1;

  final List<Completer<void>> _listGates = [];

  /// The next `GET /transactions` waits until the returned completer
  /// completes.
  Completer<void> holdList() {
    final gate = Completer<void>();
    _listGates.add(gate);
    return gate;
  }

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

  static Reply _invalid(String field, String code) => Reply.problem(
    422,
    'validation_failed',
    errors: [
      {'field': field, 'code': code},
    ],
  );

  /// Routes `/api/v1/transactions...`; null for a path it does not know.
  Future<Reply?> handle(SentRequest r, Map<String, Object?> body) async {
    const root = '/api/v1/transactions';
    if (!r.path.startsWith(root)) return null;
    final rest = r.path.substring(root.length);
    switch ((r.method, rest)) {
      case ('GET', ''):
        if (_listGates.isNotEmpty) await _listGates.removeAt(0).future;
        return _list(r.query);
      case ('POST', ''):
        return _create(body);
      case ('GET', '/tags'):
        return _tags();
      case ('GET', final path) when path.startsWith('/'):
        final item = _find(Uri.decodeComponent(path.substring(1)));
        return item == null
            ? Reply.problem(404, 'not_found')
            : Reply.json(item);
      case ('PATCH', final path) when path.startsWith('/'):
        return _update(
          Uri.decodeComponent(path.substring(1)),
          body,
          r.query['scope'] ?? 'this',
        );
      case ('DELETE', final path) when path.startsWith('/'):
        return _delete(
          Uri.decodeComponent(path.substring(1)),
          r.query['scope'] ?? 'this',
        );
    }
    return null;
  }

  /// What the entries dated after [after] up to [until] (civil days,
  /// `YYYY-MM-DD`, either bound open when null) moved on account [id]:
  /// the server's balance rule (`signedLegs`).
  int movedOn(String id, {String? after, String? until}) {
    var sum = 0;
    for (final t in items) {
      final date = t['date']! as String;
      if (after != null && date.compareTo(after) <= 0) continue;
      if (until != null && date.compareTo(until) > 0) continue;
      final amount = t['amount']! as int;
      if (t['accountId'] == id) {
        sum += t['kind'] == 'income' ? amount : -amount;
      } else if (t['toAccountId'] == id) {
        sum += (t['toAmount'] as int?) ?? amount;
      }
    }
    return sum;
  }

  Map<String, Object?>? _find(String id) {
    for (final t in items) {
      if (t['id'] == id) return t;
    }
    return null;
  }

  Reply _list(Map<String, String> query) {
    final from = query['from'];
    final to = query['to'];
    final account = query['accountId'];
    final invoice = query['invoice'];
    if (invoice != null && account == null) {
      return _invalid('accountId', 'required');
    }
    final category = query['categoryId'];
    final recurrence = query['recurrenceId'];
    final kind = query['kind'];
    final tag = query['tag'];
    final text = query['q']?.toLowerCase();
    final matches =
        [
          for (final t in items)
            if ((from == null || (t['date']! as String).compareTo(from) >= 0) &&
                (to == null || (t['date']! as String).compareTo(to) <= 0) &&
                (account == null ||
                    t['accountId'] == account ||
                    t['toAccountId'] == account) &&
                // A card's invoice: its charges and credits, and the
                // payments made to it.
                (invoice == null ||
                    (t['accountId'] == account &&
                        t['invoiceMonth'] == invoice) ||
                    (t['toAccountId'] == account &&
                        t['toInvoiceMonth'] == invoice)) &&
                (category == null || t['categoryId'] == category) &&
                (recurrence == null ||
                    (t['recurrence'] as Map?)?['id'] == recurrence) &&
                (kind == null || t['kind'] == kind) &&
                (tag == null || (t['tags']! as List).contains(tag)) &&
                (text == null ||
                    (t['description']! as String).toLowerCase().contains(text)))
              t,
        ]..sort((a, b) {
          final byDate = (b['date']! as String).compareTo(a['date']! as String);
          return byDate != 0
              ? byDate
              : (b['id']! as String).compareTo(a['id']! as String);
        });
    final start = int.tryParse(query['cursor'] ?? '') ?? 0;
    final size = int.tryParse(query['limit'] ?? '') ?? pageSize;
    if (size < 1 || size > 100) return _invalid('limit', 'out_of_range');
    final end = (start + size).clamp(0, matches.length);
    return Reply.json({
      'transactions': matches.sublist(start.clamp(0, matches.length), end),
      'nextCursor': end < matches.length ? '$end' : null,
    });
  }

  Reply _tags() {
    final counts = <String, int>{};
    for (final t in items) {
      for (final tag in t['tags']! as List) {
        counts[tag as String] = (counts[tag] ?? 0) + 1;
      }
    }
    final tags = counts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        return byCount != 0 ? byCount : a.key.compareTo(b.key);
      });
    return Reply.json({
      'tags': [
        for (final e in tags) {'tag': e.key, 'count': e.value},
      ],
    });
  }

  Reply _create(Map<String, Object?> body) {
    final kind = body['kind'] as String?;
    final amount = body['amount'] as int? ?? 0;
    if (amount <= 0) return _invalid('amount', 'required');
    final account = _account(body['accountId']);
    if (account == null) return _invalid('accountId', 'invalid');
    if (account['archived'] == true) return _invalid('accountId', 'archived');
    final transfer = kind == 'transfer';
    final to = transfer ? _account(body['toAccountId']) : null;
    if (transfer && to == null) return _invalid('toAccountId', 'required');
    if (!transfer && body['categoryId'] == null) {
      return _invalid('categoryId', 'required');
    }
    if (transfer &&
        to!['currency'] != account['currency'] &&
        body['toAmount'] == null) {
      return _invalid('toAmount', 'required');
    }
    final day = parseCivilDate(body['date']! as String);
    final card = _card(account);
    final named = YearMonth.tryParse(body['invoiceMonth'] as String?);
    final count = body['installments'] as int? ?? 1;
    final each = amount ~/ count;
    final group = count > 1 ? 'g-new-$_next' : null;
    final created = <Map<String, Object?>>[];
    for (var i = 0; i < count; i++) {
      final date = YearMonth.of(day).addMonths(i).day(day.day);
      final invoice = card == null
          ? null
          : (named?.addMonths(i) ?? card.invoiceFor(date));
      final toCard = _card(to);
      created.add(
        transactionJson(
          id: 't-new-${_next++}',
          kind: kind!,
          accountId: account['id']! as String,
          currency: account['currency']! as String,
          categoryId: transfer ? null : body['categoryId'] as String?,
          toAccountId: to?['id'] as String?,
          toCurrency: to?['currency'] as String?,
          amount: i == 0 ? amount - each * (count - 1) : each,
          toAmount: transfer ? (body['toAmount'] as int? ?? amount) : null,
          date: civilDate(date),
          invoiceMonth: invoice?.toString(),
          toInvoiceMonth: toCard == null
              ? null
              : (body['toInvoiceMonth'] as String? ??
                    toCard.paymentInvoice(date).toString()),
          description: body['description'] as String? ?? '',
          tags: [...?(body['tags'] as List?)?.cast<String>()],
          installment: group == null
              ? null
              : {'groupId': group, 'number': i + 1, 'count': count},
        ),
      );
    }
    items = [...items, ...created];
    return Reply.json(created.first, status: 201);
  }

  /// The transactions of [t]'s series that [scope] reaches, [t] included.
  List<Map<String, Object?>> _reach(Map<String, Object?> t, String scope) {
    final installment = t['installment'] as Map<String, Object?>?;
    final recurrence = t['recurrence'] as Map<String, Object?>?;
    if (scope == 'this' || (installment == null && recurrence == null)) {
      return [t];
    }
    return [
      for (final o in items)
        if (installment != null &&
                (o['installment'] as Map?)?['groupId'] ==
                    installment['groupId'] &&
                (scope == 'all' ||
                    ((o['installment']! as Map)['number']! as int) >=
                        (installment['number']! as int)) ||
            recurrence != null &&
                (o['recurrence'] as Map?)?['id'] == recurrence['id'] &&
                (scope == 'all' ||
                    (o['date']! as String).compareTo(t['date']! as String) >=
                        0))
          o,
    ];
  }

  Reply _update(String id, Map<String, Object?> body, String scope) {
    final t = _find(id);
    if (t == null) return Reply.problem(404, 'not_found');
    if (t['installment'] != null &&
        body['accountId'] != null &&
        body['accountId'] != t['accountId'] &&
        scope != 'all') {
      return _invalid('scope', 'invalid');
    }
    if (body['amount'] case final int amount when amount <= 0) {
      return _invalid('amount', 'required');
    }
    final reached = {for (final o in _reach(t, scope)) o['id']};
    const shared = [
      'accountId',
      'categoryId',
      'toAccountId',
      'amount',
      'toAmount',
      'description',
      'tags',
    ];
    items = [
      for (final o in items)
        if (o['id'] == id)
          {...o, ...body}
        else if (reached.contains(o['id']))
          {
            ...o,
            for (final key in shared)
              if (body.containsKey(key)) key: body[key],
          }
        else
          o,
    ];
    return Reply.json(_find(id));
  }

  Reply _delete(String id, String scope) {
    final t = _find(id);
    if (t == null) return Reply.problem(404, 'not_found');
    final reached = {for (final o in _reach(t, scope)) o['id']};
    items = [
      for (final o in items)
        if (!reached.contains(o['id'])) o,
    ];
    return const Reply(204);
  }
}
