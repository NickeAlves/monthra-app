import 'dart:async';

import 'fake_api.dart';

/// An investment as kept by [InvestmentStore] (stored fields; the
/// position is rebuilt on every answer).
Map<String, Object?> investmentJson({
  required String id,
  required String name,
  required String type,
  required String mode,
  String currency = 'BRL',
  String? ticker,
  String? accountId,
}) => {
  'id': id,
  'name': name,
  'type': type,
  'mode': mode,
  'currency': currency,
  'ticker': ticker,
  'accountId': accountId,
  'source': 'manual',
  'createdAt': '2026-01-10T12:00:00Z',
  'updatedAt': '2026-01-10T12:00:00Z',
};

/// A movement as the API answers it: the fields outside its shape null.
Map<String, Object?> movementJson({
  required String id,
  required String investmentId,
  required String type,
  required String date,
  String? quantity,
  String? price,
  int? amount,
  int? fees,
  String? categoryId,
}) => {
  'id': id,
  'investmentId': investmentId,
  'type': type,
  'date': date,
  'quantity': quantity,
  'price': price,
  'amount': amount,
  'fees': fees,
  'categoryId': categoryId,
  'createdAt': '2026-01-10T12:00:00Z',
  'updatedAt': '2026-01-10T12:00:00Z',
};

/// The demo person's portfolio: Petrobras in units (two buys, a sale, a
/// payout and a quote: 11 units at R$ 41,50 = R$ 456,50), a CDB by value
/// (R$ 5.000,00 in, R$ 5.234,56 now), an ETF in dollars with no quote but
/// its buy, and a closed bitcoin position.
({List<Map<String, Object?>> investments, List<Map<String, Object?>> movements})
demoPortfolio() => (
  investments: [
    investmentJson(
      id: 'inv-petr',
      name: 'Petrobras',
      type: 'stock',
      mode: 'units',
      ticker: 'PETR4',
    ),
    investmentJson(
      id: 'inv-cdb',
      name: 'CDB Banco Azul',
      type: 'fixed_income',
      mode: 'value',
      accountId: 'acc-checking',
    ),
    investmentJson(
      id: 'inv-voo',
      name: 'Vanguard S&P 500',
      type: 'etf',
      mode: 'units',
      currency: 'USD',
      ticker: 'VOO',
    ),
    investmentJson(
      id: 'inv-btc',
      name: 'Bitcoin',
      type: 'crypto',
      mode: 'units',
      ticker: 'BTC',
    ),
  ],
  movements: [
    movementJson(
      id: 'mov-1',
      investmentId: 'inv-petr',
      type: 'buy',
      date: '2026-10-01',
      quantity: '10',
      amount: 38420,
      fees: 490,
    ),
    movementJson(
      id: 'mov-2',
      investmentId: 'inv-petr',
      type: 'buy',
      date: '2026-10-15',
      quantity: '5',
      amount: 20000,
      fees: 0,
    ),
    movementJson(
      id: 'mov-3',
      investmentId: 'inv-petr',
      type: 'sell',
      date: '2026-11-03',
      quantity: '4',
      amount: 17200,
      fees: 300,
    ),
    movementJson(
      id: 'mov-4',
      investmentId: 'inv-petr',
      type: 'income',
      date: '2026-11-10',
      amount: 1250,
      categoryId: 'cat-side_income',
    ),
    movementJson(
      id: 'mov-5',
      investmentId: 'inv-petr',
      type: 'valuation',
      date: '2026-11-20',
      price: '41.5',
    ),
    movementJson(
      id: 'mov-6',
      investmentId: 'inv-cdb',
      type: 'buy',
      date: '2026-06-01',
      amount: 500000,
      fees: 0,
    ),
    movementJson(
      id: 'mov-7',
      investmentId: 'inv-cdb',
      type: 'valuation',
      date: '2026-11-01',
      amount: 523456,
    ),
    movementJson(
      id: 'mov-8',
      investmentId: 'inv-voo',
      type: 'buy',
      date: '2026-09-10',
      quantity: '2',
      amount: 98000,
      fees: 0,
    ),
    movementJson(
      id: 'mov-9',
      investmentId: 'inv-btc',
      type: 'buy',
      date: '2026-03-01',
      quantity: '0.05',
      amount: 1500000,
      fees: 0,
    ),
    movementJson(
      id: 'mov-10',
      investmentId: 'inv-btc',
      type: 'sell',
      date: '2026-08-01',
      quantity: '0.05',
      amount: 1800000,
      fees: 0,
    ),
  ],
);

/// The investment routes of a fake API, on what it keeps ([investments],
/// [movements]). Positions are rebuilt on every answer the way the server
/// does (`domain.BuildPosition`: a day's movements buy, sell, income,
/// fee, valuation; costs leave at the average; rounding half up), and the
/// server's refusals are kept: a movement field outside its shape is
/// `invalid` (so tests catch a client sending one), a sale beyond the
/// units held that day is `422 quantity: exceeds_position`, a deletion
/// that uncovers a later sale `409 exceeds_position`, a mode or currency
/// in a patch is a `400`, past [maxInvestments] `409 limit_reached`.
final class InvestmentStore {
  new({
    required this.accounts,
    required this.categories,
    List<Map<String, Object?>>? investments,
    List<Map<String, Object?>>? movements,
  }) : investments = investments ?? [],
       movements = movements ?? [];

  final List<Map<String, Object?>> Function() accounts;
  final List<Map<String, Object?>> Function() categories;
  List<Map<String, Object?>> investments;
  List<Map<String, Object?>> movements;

  /// How many investments a person may hold (the server's is 200).
  int maxInvestments = 200;

  /// The page size when the request names none.
  static const int pageSize = 50;

  int _next = 100;

  final List<Completer<void>> _listGates = [];

  /// The next `GET /investments` waits until the returned completer
  /// completes.
  Completer<void> holdList() {
    final gate = Completer<void>();
    _listGates.add(gate);
    return gate;
  }

  Map<String, Object?>? _find(String id) =>
      investments.where((i) => i['id'] == id).firstOrNull;

  List<Map<String, Object?>> _movesOf(String id) => [
    for (final m in movements)
      if (m['investmentId'] == id) m,
  ];

  // ---- positions -------------------------------------------------------

  static final BigInt _one = BigInt.from(100000000);
  static final BigInt _centsPerScaledSquared = BigInt.from(10).pow(14);

  static BigInt? _scaled(Object? wire) {
    if (wire is! String) return null;
    final dot = wire.indexOf('.');
    final whole = dot < 0 ? wire : wire.substring(0, dot);
    final frac = dot < 0 ? '' : wire.substring(dot + 1);
    return BigInt.parse(whole) * _one + BigInt.parse(frac.padRight(8, '0'));
  }

  static String _wire(BigInt v) {
    final whole = v ~/ _one;
    final frac = (v % _one)
        .toString()
        .padLeft(8, '0')
        .replaceFirst(RegExp(r'0+$'), '');
    return frac.isEmpty ? '$whole' : '$whole.$frac';
  }

  static BigInt _divRound(BigInt n, BigInt d) => (n + (d >> 1)) ~/ d;

  static const List<String> _dayOrder = [
    'buy',
    'sell',
    'income',
    'fee',
    'valuation',
  ];

  static int _order(Map<String, Object?> a, Map<String, Object?> b) {
    final byDate = (a['date']! as String).compareTo(b['date']! as String);
    if (byDate != 0) return byDate;
    final byType = _dayOrder
        .indexOf(a['type']! as String)
        .compareTo(_dayOrder.indexOf(b['type']! as String));
    if (byType != 0) return byType;
    return _idNumber(a).compareTo(_idNumber(b));
  }

  static int _idNumber(Map<String, Object?> m) =>
      int.tryParse((m['id']! as String).replaceAll(RegExp('[^0-9]'), '')) ?? 0;

  /// The position of [moves] in [mode], or null when a sale sells more
  /// than is held on its day.
  static Map<String, Object?>? _position(
    String mode,
    List<Map<String, Object?>> moves,
  ) {
    final units = mode == 'units';
    final sorted = [...moves]..sort(_order);
    var qty = BigInt.zero;
    BigInt? price;
    String? valuedOn;
    var value = 0;
    var invested = 0;
    var contributed = 0;
    var realized = 0;
    var income = 0;
    var fees = 0;
    for (final m in sorted) {
      final amount = (m['amount'] as int?) ?? 0;
      final fee = (m['fees'] as int?) ?? 0;
      final date = m['date']! as String;
      switch (m['type']) {
        case 'buy':
          invested += amount + fee;
          contributed += amount + fee;
          if (units) {
            final q = _scaled(m['quantity'])!;
            qty += q;
            price = _divRound(BigInt.from(amount) * _centsPerScaledSquared, q);
            valuedOn = date;
          } else {
            value += amount;
          }
        case 'sell':
          if (units) {
            final q = _scaled(m['quantity'])!;
            if (q > qty) return null;
            final out = q == qty
                ? invested
                : _divRound(BigInt.from(invested) * q, qty).toInt();
            invested -= out;
            qty -= q;
            realized += amount - fee - out;
            price = _divRound(BigInt.from(amount) * _centsPerScaledSquared, q);
            valuedOn = date;
          } else {
            final int out;
            if (amount < value) {
              out = _divRound(
                BigInt.from(invested) * BigInt.from(amount),
                BigInt.from(value),
              ).toInt();
              value -= amount;
            } else {
              out = invested;
              value = 0;
            }
            invested -= out;
            realized += amount - fee - out;
          }
        case 'income':
          income += amount;
        case 'fee':
          fees += amount;
        case 'valuation':
          if (units) {
            price = _scaled(m['price']);
          } else {
            value = amount;
          }
          valuedOn = date;
      }
    }
    String? average;
    if (units) {
      value = qty > BigInt.zero && price != null
          ? _divRound(qty * price, _centsPerScaledSquared).toInt()
          : 0;
      if (qty > BigInt.zero) {
        average = _wire(
          _divRound(BigInt.from(invested) * _centsPerScaledSquared, qty),
        );
      }
    }
    final unrealized = value - invested;
    final totalReturn = unrealized + realized + income - fees;
    return {
      'quantity': units ? _wire(qty) : null,
      'averagePrice': average,
      'price': units && price != null ? _wire(price) : null,
      'valuedOn': valuedOn,
      'value': value,
      'invested': invested,
      'contributed': contributed,
      'unrealizedGain': unrealized,
      'realizedGain': realized,
      'income': income,
      'fees': fees,
      'totalReturn': totalReturn,
      'returnBps': contributed > 0
          ? (totalReturn * 10000 / contributed).round()
          : null,
    };
  }

  Map<String, Object?> _shown(Map<String, Object?> investment) => {
    ...investment,
    'position': _position(
      investment['mode']! as String,
      _movesOf(investment['id']! as String),
    ),
  };

  /// The position of investment [id], as `GET /investments` answers it.
  Map<String, Object?> positionOf(String id) =>
      _shown(_find(id)!)['position']! as Map<String, Object?>;

  Reply _portfolio() {
    final shown = [for (final i in investments) _shown(i)];
    final byCurrency = <String, List<Map<String, Object?>>>{};
    for (final i in shown) {
      (byCurrency[i['currency']! as String] ??= []).add(i);
    }
    final totals = [
      for (final currency in byCurrency.keys.toList()..sort())
        _total(currency, byCurrency[currency]!),
    ];
    return Reply.json({'investments': shown, 'totals': totals});
  }

  static Map<String, Object?> _total(
    String currency,
    List<Map<String, Object?>> items,
  ) {
    int sum(String key) =>
        items.fold(0, (s, i) => s + ((i['position']! as Map)[key]! as int));
    final byType = <String, int>{};
    for (final i in items) {
      final type = i['type']! as String;
      byType[type] =
          (byType[type] ?? 0) + ((i['position']! as Map)['value']! as int);
    }
    final contributed = sum('contributed');
    final totalReturn = sum('totalReturn');
    return {
      'currency': currency,
      'value': sum('value'),
      'invested': sum('invested'),
      'contributed': contributed,
      'unrealizedGain': sum('unrealizedGain'),
      'realizedGain': sum('realizedGain'),
      'income': sum('income'),
      'fees': sum('fees'),
      'totalReturn': totalReturn,
      'returnBps': contributed > 0
          ? (totalReturn * 10000 / contributed).round()
          : null,
      'byType': [
        for (final e
            in byType.entries.toList()..sort((a, b) {
              final v = b.value.compareTo(a.value);
              return v != 0 ? v : a.key.compareTo(b.key);
            }))
          {'type': e.key, 'value': e.value},
      ],
    };
  }

  // ---- investments -----------------------------------------------------

  static const Set<String> _types = {
    'fixed_income',
    'stock',
    'real_estate_fund',
    'etf',
    'crypto',
    'fund',
    'pension',
    'other',
  };

  /// The field errors of an account link, as the server checks it.
  List<Map<String, String>> _accountErrors(String? id, String currency) {
    if (id == null || id.isEmpty) return const [];
    final account = accounts().where((a) => a['id'] == id).firstOrNull;
    if (account == null || account['type'] == 'credit_card') {
      return [
        {'field': 'accountId', 'code': 'invalid'},
      ];
    }
    if (account['archived'] == true) {
      return [
        {'field': 'accountId', 'code': 'archived'},
      ];
    }
    if (account['currency'] != currency) {
      return [
        {'field': 'accountId', 'code': 'currency_mismatch'},
      ];
    }
    return const [];
  }

  Reply _create(Map<String, Object?> body) {
    if (investments.length >= maxInvestments) {
      return Reply.problem(409, 'limit_reached');
    }
    final name = (body['name'] as String?)?.trim() ?? '';
    final type = body['type'] as String?;
    final currency = body['currency'] as String?;
    final mode = (body['mode'] as String?) ?? '';
    final errors = [
      if (name.isEmpty) {'field': 'name', 'code': 'required'},
      if (!_types.contains(type)) {'field': 'type', 'code': 'invalid'},
      if (!{'BRL', 'USD', 'EUR'}.contains(currency))
        {'field': 'currency', 'code': 'invalid'},
      if (!{'', 'units', 'value'}.contains(mode))
        {'field': 'mode', 'code': 'invalid'},
      ..._accountErrors(body['accountId'] as String?, currency ?? ''),
    ];
    if (errors.isNotEmpty) {
      return Reply.problem(422, 'validation_failed', errors: errors);
    }
    final defaultMode =
        {'stock', 'real_estate_fund', 'etf', 'crypto'}.contains(type)
        ? 'units'
        : 'value';
    final ticker = (body['ticker'] as String?)?.trim().toUpperCase() ?? '';
    final account = body['accountId'] as String?;
    final item = investmentJson(
      id: 'inv-${_next++}',
      name: name,
      type: type!,
      mode: mode.isEmpty ? defaultMode : mode,
      currency: currency!,
      ticker: ticker.isEmpty ? null : ticker,
      accountId: account == null || account.isEmpty ? null : account,
    );
    investments = [...investments, item];
    return Reply.json(_shown(item), status: 201);
  }

  Reply _update(String id, Map<String, Object?> body) {
    final item = _find(id);
    if (item == null) return Reply.problem(404, 'not_found');
    const allowed = {'name', 'type', 'ticker', 'accountId'};
    if (body.keys.any((k) => !allowed.contains(k))) {
      return Reply.problem(400, 'bad_request');
    }
    final next = {...item};
    final errors = <Map<String, String>>[];
    if (body['name'] case final String name) {
      if (name.trim().isEmpty) {
        errors.add({'field': 'name', 'code': 'required'});
      }
      next['name'] = name.trim();
    }
    if (body['type'] case final String type) {
      if (!_types.contains(type)) {
        errors.add({'field': 'type', 'code': 'invalid'});
      }
      next['type'] = type;
    }
    if (body['ticker'] case final String ticker) {
      next['ticker'] = ticker.trim().isEmpty
          ? null
          : ticker.trim().toUpperCase();
    }
    if (body['accountId'] case final String account) {
      if (account != item['accountId']) {
        errors.addAll(_accountErrors(account, item['currency']! as String));
      }
      next['accountId'] = account.isEmpty ? null : account;
    }
    if (errors.isNotEmpty) {
      return Reply.problem(422, 'validation_failed', errors: errors);
    }
    investments = [
      for (final i in investments)
        if (i['id'] == id) next else i,
    ];
    return Reply.json(_shown(next));
  }

  // ---- movements -------------------------------------------------------

  static const List<String> _movementFields = [
    'quantity',
    'price',
    'amount',
    'fees',
    'categoryId',
  ];

  static Set<String> _shape(String type, String mode) {
    final units = mode == 'units';
    return switch (type) {
      'buy' ||
      'sell' => units ? {'quantity', 'amount', 'fees'} : {'amount', 'fees'},
      'income' => {'amount', 'categoryId'},
      'fee' => {'amount'},
      'valuation' => units ? {'price'} : {'amount'},
      _ => {},
    };
  }

  /// The field errors of [m] (a whole movement) as the server checks it,
  /// with [sent] the fields the request carried.
  List<Map<String, String>> _movementErrors(
    Map<String, Object?> m,
    String mode,
    Set<String> sent,
    String today,
  ) {
    final type = m['type']! as String;
    final shape = _shape(type, mode);
    final errors = <Map<String, String>>[
      for (final f in sent)
        if (_movementFields.contains(f) && !shape.contains(f))
          {'field': f, 'code': 'invalid'},
    ];
    for (final f in shape) {
      if (f != 'fees' && m[f] == null) {
        errors.add({'field': f, 'code': 'required'});
      }
    }
    final date = m['date'] as String?;
    if (date == null || date.isEmpty) {
      errors.add({'field': 'date', 'code': 'required'});
    } else if (date.compareTo(today) > 0) {
      errors.add({'field': 'date', 'code': 'out_of_range'});
    }
    final amount = m['amount'] as int?;
    if (shape.contains('amount') && amount != null) {
      if (amount < (type == 'valuation' ? 0 : 1)) {
        errors.add({'field': 'amount', 'code': 'out_of_range'});
      }
    }
    if (shape.contains('quantity') && m['quantity'] != null) {
      final q = m['quantity'];
      if (q is! String ||
          !RegExp(r'^[0-9]{1,11}(\.[0-9]{1,8})?$').hasMatch(q)) {
        errors.add({'field': 'quantity', 'code': 'invalid'});
      } else if (_scaled(q) == BigInt.zero) {
        errors.add({'field': 'quantity', 'code': 'out_of_range'});
      }
    }
    if (shape.contains('categoryId') && m['categoryId'] != null) {
      final category = categories()
          .where((c) => c['id'] == m['categoryId'])
          .firstOrNull;
      if (category == null) {
        errors.add({'field': 'categoryId', 'code': 'invalid'});
      } else if (category['kind'] != 'income') {
        errors.add({'field': 'categoryId', 'code': 'kind_mismatch'});
      }
    }
    return errors;
  }

  static String _today(Map<String, Object?> query) =>
      (query['asOf'] as String?) ?? '2026-11-23';

  Reply _movementsPage(String id, Map<String, Object?> query) {
    final type = query['type'] as String?;
    final limit = int.tryParse((query['limit'] as String?) ?? '') ?? pageSize;
    final offset = int.tryParse((query['cursor'] as String?) ?? '') ?? 0;
    final all = [
      for (final m in _movesOf(id))
        if (type == null || m['type'] == type) m,
    ]..sort((a, b) => -_order(a, b));
    final page = all.skip(offset).take(limit).toList();
    final end = offset + page.length;
    return Reply.json({
      'movements': page,
      'nextCursor': end < all.length ? '$end' : null,
    });
  }

  Reply _createMovement(
    Map<String, Object?> investment,
    Map<String, Object?> body,
    String today,
  ) {
    final id = investment['id']! as String;
    final mode = investment['mode']! as String;
    final type = body['type'] as String?;
    if (!_dayOrder.contains(type)) {
      return Reply.problem(
        422,
        'validation_failed',
        errors: [
          {'field': 'type', 'code': 'invalid'},
        ],
      );
    }
    final shape = _shape(type!, mode);
    final m = movementJson(
      id: 'mov-${_next++}',
      investmentId: id,
      type: type,
      date: (body['date'] as String?) ?? '',
      quantity: shape.contains('quantity') ? body['quantity'] as String? : null,
      price: shape.contains('price') ? body['price'] as String? : null,
      amount: shape.contains('amount') ? body['amount'] as int? : null,
      fees: shape.contains('fees') ? (body['fees'] as int?) ?? 0 : null,
      categoryId: shape.contains('categoryId')
          ? body['categoryId'] as String?
          : null,
    );
    final errors = _movementErrors(m, mode, body.keys.toSet(), today);
    if (errors.isNotEmpty) {
      return Reply.problem(422, 'validation_failed', errors: errors);
    }
    if (_position(mode, [..._movesOf(id), m]) == null) {
      return Reply.problem(
        422,
        'validation_failed',
        errors: [
          {'field': 'quantity', 'code': 'exceeds_position'},
        ],
      );
    }
    movements = [...movements, m];
    return Reply.json(m, status: 201);
  }

  Reply _updateMovement(
    Map<String, Object?> investment,
    String movementId,
    Map<String, Object?> body,
    String today,
  ) {
    final id = investment['id']! as String;
    final mode = investment['mode']! as String;
    final before = _movesOf(id).where((m) => m['id'] == movementId).firstOrNull;
    if (before == null) return Reply.problem(404, 'not_found');
    const allowed = {'date', ..._movementFields};
    if (body.keys.any((k) => !allowed.contains(k))) {
      return Reply.problem(400, 'bad_request');
    }
    final next = {...before, ...body};
    final errors = _movementErrors(next, mode, body.keys.toSet(), today);
    if (errors.isNotEmpty) {
      return Reply.problem(422, 'validation_failed', errors: errors);
    }
    final others = [
      for (final m in _movesOf(id))
        if (m['id'] != movementId) m,
    ];
    if (_position(mode, [...others, next]) == null) {
      return Reply.problem(
        422,
        'validation_failed',
        errors: [
          {'field': 'quantity', 'code': 'exceeds_position'},
        ],
      );
    }
    movements = [
      for (final m in movements)
        if (m['id'] == movementId) next else m,
    ];
    return Reply.json(next);
  }

  Reply _deleteMovement(Map<String, Object?> investment, String movementId) {
    final id = investment['id']! as String;
    final target = _movesOf(id).where((m) => m['id'] == movementId).firstOrNull;
    if (target == null) return Reply.problem(404, 'not_found');
    final others = [
      for (final m in _movesOf(id))
        if (m['id'] != movementId) m,
    ];
    if (_position(investment['mode']! as String, others) == null) {
      return Reply.problem(409, 'exceeds_position');
    }
    movements = [...movements]..remove(target);
    return const Reply(204);
  }

  /// Whether a payout uses category [id] (deleting it is refused).
  bool usesCategory(String id) =>
      movements.any((m) => m['type'] == 'income' && m['categoryId'] == id);

  /// Moves the payouts of category [from] to [to].
  void reassignCategory(String from, String to) => movements = [
    for (final m in movements)
      if (m['categoryId'] == from) {...m, 'categoryId': to} else m,
  ];

  /// Unlinks account [id] from every investment (its deletion).
  void unlinkAccount(String id) => investments = [
    for (final i in investments)
      if (i['accountId'] == id) {...i, 'accountId': null} else i,
  ];

  /// Routes `/api/v1/investments...`; null for a path it does not know.
  Future<Reply?> handle(SentRequest r, Map<String, Object?> body) async {
    const root = '/api/v1/investments';
    if (!r.path.startsWith(root)) return null;
    final parts = r.path
        .substring(root.length)
        .split('/')
        .where((p) => p.isNotEmpty)
        .map(Uri.decodeComponent)
        .toList();
    final today = _today(r.query);
    switch ((r.method, parts)) {
      case ('GET', []):
        if (_listGates.isNotEmpty) await _listGates.removeAt(0).future;
        return _portfolio();
      case ('POST', []):
        return _create(body);
      case ('GET', [final id]):
        final item = _find(id);
        return item == null
            ? Reply.problem(404, 'not_found')
            : Reply.json(_shown(item));
      case ('PATCH', [final id]):
        return _update(id, body);
      case ('DELETE', [final id]):
        final item = _find(id);
        if (item == null) return Reply.problem(404, 'not_found');
        investments = [...investments]..remove(item);
        movements = [
          for (final m in movements)
            if (m['investmentId'] != id) m,
        ];
        return const Reply(204);
    }
    if (parts.length < 2 || parts[1] != 'movements') return null;
    final investment = _find(parts[0]);
    if (investment == null) return Reply.problem(404, 'not_found');
    switch ((r.method, parts.length)) {
      case ('GET', 2):
        return _movementsPage(parts[0], r.query);
      case ('POST', 2):
        return _createMovement(investment, body, today);
      case ('PATCH', 3):
        return _updateMovement(investment, parts[2], body, today);
      case ('DELETE', 3):
        return _deleteMovement(investment, parts[2]);
    }
    return null;
  }
}
