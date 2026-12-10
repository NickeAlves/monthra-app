import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/features/investments/data/models/investment.dart';
import 'package:monthra/features/investments/data/models/investment_drafts.dart';
import 'package:monthra/features/investments/domain/fixed_decimal.dart';
import 'package:monthra/features/investments/domain/movement_shape.dart';
import 'package:monthra/features/investments/domain/portfolio_view.dart';

import '../../helpers/investment_store.dart';

Map<String, Object?> _position({
  int value = 0,
  int contributed = 0,
  String? quantity,
}) => {
  'quantity': quantity,
  'value': value,
  'invested': contributed,
  'contributed': contributed,
  'unrealizedGain': value - contributed,
  'realizedGain': 0,
  'income': 0,
  'fees': 0,
  'totalReturn': value - contributed,
  'returnBps': null,
};

Investment _investment(
  String id, {
  String type = 'stock',
  String mode = 'units',
  String currency = 'BRL',
  int value = 0,
  String? quantity = '1',
  String? name,
}) => Investment.fromJson({
  ...investmentJson(
    id: id,
    name: name ?? id,
    type: type,
    mode: mode,
    currency: currency,
  ),
  'position': _position(value: value, quantity: quantity),
});

void main() {
  group('reading the API', () {
    test('an investment with its position', () {
      final i = Investment.fromJson({
        ...investmentJson(
          id: 'inv-1',
          name: 'Petrobras',
          type: 'real_estate_fund',
          mode: 'units',
          ticker: 'HGLG11',
          accountId: 'acc-1',
        ),
        'position': {
          ..._position(value: 45650, contributed: 58910, quantity: '11'),
          'averagePrice': '39.27363636',
          'price': '41.5',
          'valuedOn': '2026-11-20',
          'returnBps': 830,
        },
      });
      expect(i.type, InvestmentType.realEstateFund);
      expect(i.isUnits, isTrue);
      expect(i.ticker, 'HGLG11');
      expect(i.position.quantityValue, FixedDecimal.tryParse('11'));
      expect(i.position.priceValue, FixedDecimal.tryParse('41.5'));
      expect(i.position.valuedOn, DateTime(2026, 11, 20));
      expect(i.position.returnBps, 830);
      expect(i.position.isClosed, isFalse);
    });

    test('unknown enum values are kept apart', () {
      final i = Investment.fromJson({
        ...investmentJson(id: 'x', name: 'x', type: 'bond', mode: 'shares'),
        'source': 'robot',
        'position': _position(),
      });
      expect(i.type, InvestmentType.unknown);
      expect(i.mode, InvestmentMode.unknown);
      expect(i.source, InvestmentSource.unknown);
    });

    test('a units position at zero is closed', () {
      expect(_investment('a', quantity: '0').position.isClosed, isTrue);
      expect(
        _investment('b', mode: 'value', quantity: null).position.isClosed,
        isFalse,
      );
    });

    test('a movement', () {
      final m = Movement.fromJson(
        movementJson(
          id: 'm',
          investmentId: 'i',
          type: 'sell',
          date: '2026-11-03',
          quantity: '4',
          amount: 17200,
          fees: 300,
        ),
      );
      expect(m.type, MovementType.sell);
      expect(m.date, DateTime(2026, 11, 3));
      expect(m.quantityValue, FixedDecimal.tryParse('4'));
    });
  });

  group('types', () {
    test('wire names and default modes follow the server', () {
      expect(InvestmentType.fixedIncome.wire, 'fixed_income');
      expect(InvestmentType.realEstateFund.wire, 'real_estate_fund');
      expect(InvestmentType.crypto.wire, 'crypto');
      for (final t in [
        InvestmentType.stock,
        InvestmentType.realEstateFund,
        InvestmentType.etf,
        InvestmentType.crypto,
      ]) {
        expect(t.defaultMode, InvestmentMode.units, reason: t.name);
      }
      for (final t in [
        InvestmentType.fixedIncome,
        InvestmentType.fund,
        InvestmentType.pension,
        InvestmentType.other,
      ]) {
        expect(t.defaultMode, InvestmentMode.value, reason: t.name);
      }
    });

    test('the movement shapes are the server ShapeOf table', () {
      const u = InvestmentMode.units;
      const v = InvestmentMode.value;
      const q = MovementField.quantity;
      const a = MovementField.amount;
      const f = MovementField.fees;
      const p = MovementField.price;
      const c = MovementField.categoryId;
      expect(movementShape(MovementType.buy, u), {q, a, f});
      expect(movementShape(MovementType.sell, u), {q, a, f});
      expect(movementShape(MovementType.buy, v), {a, f});
      expect(movementShape(MovementType.income, u), {a, c});
      expect(movementShape(MovementType.income, v), {a, c});
      expect(movementShape(MovementType.fee, u), {a});
      expect(movementShape(MovementType.valuation, u), {p});
      expect(movementShape(MovementType.valuation, v), {a});
    });
  });

  group('what goes out', () {
    test('a new investment leaves out an empty ticker and no account', () {
      expect(
        const InvestmentDraft(
          name: 'CDB',
          type: InvestmentType.fixedIncome,
          mode: InvestmentMode.value,
          currency: Currency.brl,
          ticker: '',
        ).toJson(),
        {
          'name': 'CDB',
          'type': 'fixed_income',
          'mode': 'value',
          'currency': 'BRL',
        },
      );
    });

    test('changes send what changed; empty clears ticker and account', () {
      final before = Investment.fromJson({
        ...investmentJson(
          id: 'i',
          name: 'Petro',
          type: 'stock',
          mode: 'units',
          ticker: 'PETR4',
          accountId: 'acc-1',
        ),
        'position': _position(),
      });
      expect(
        InvestmentChanges.between(
          before: before,
          name: 'Petro',
          type: InvestmentType.stock,
          ticker: 'PETR4',
          accountId: 'acc-1',
        ).isEmpty,
        isTrue,
      );
      expect(
        InvestmentChanges.between(
          before: before,
          name: 'Petrobras',
          type: InvestmentType.etf,
          ticker: '',
          accountId: null,
        ).toJson(),
        {'name': 'Petrobras', 'type': 'etf', 'ticker': '', 'accountId': ''},
      );
    });

    test('a movement sends only the fields of its shape', () {
      final values = MovementValues(
        date: DateTime(2026, 11, 3),
        quantity: FixedDecimal.tryParse('4'),
        price: FixedDecimal.tryParse('43'),
        amount: 17200,
        fees: 0,
        categoryId: 'cat',
      );
      expect(
        MovementDraft(
          type: MovementType.sell,
          mode: InvestmentMode.units,
          values: values,
        ).toJson(),
        {
          'type': 'sell',
          'date': '2026-11-03',
          'quantity': '4',
          'amount': 17200,
        },
      );
      expect(
        MovementDraft(
          type: MovementType.income,
          mode: InvestmentMode.units,
          values: values,
        ).toJson(),
        {
          'type': 'income',
          'date': '2026-11-03',
          'amount': 17200,
          'categoryId': 'cat',
        },
      );
      expect(
        MovementDraft(
          type: MovementType.valuation,
          mode: InvestmentMode.units,
          values: values,
        ).toJson(),
        {'type': 'valuation', 'date': '2026-11-03', 'price': '43'},
      );
      expect(
        MovementDraft(
          type: MovementType.valuation,
          mode: InvestmentMode.value,
          values: MovementValues(date: DateTime(2026, 11, 3), amount: 0),
        ).toJson(),
        {'type': 'valuation', 'date': '2026-11-03', 'amount': 0},
      );
    });

    test('movement changes send what changed within the shape', () {
      final before = Movement.fromJson(
        movementJson(
          id: 'm',
          investmentId: 'i',
          type: 'buy',
          date: '2026-10-01',
          quantity: '10',
          amount: 38420,
          fees: 0,
        ),
      );
      MovementChanges diff(MovementValues after) => MovementChanges.between(
        before: before,
        mode: InvestmentMode.units,
        after: after,
      );
      expect(
        diff(
          MovementValues(
            date: DateTime(2026, 10),
            quantity: FixedDecimal.tryParse('10.0'),
            amount: 38420,
            fees: 0,
          ),
        ).isEmpty,
        isTrue,
      );
      expect(
        diff(
          MovementValues(
            date: DateTime(2026, 10, 2),
            quantity: FixedDecimal.tryParse('12'),
            amount: 38420,
            fees: 490,
          ),
        ).toJson(),
        {'date': '2026-10-02', 'quantity': '12', 'fees': 490},
      );
    });
  });

  group('the portfolio view', () {
    test('currencies: the preferred first, then by code', () {
      final view = PortfolioView.build(
        Portfolio(
          investments: [
            _investment('a', currency: 'USD', value: 10),
            _investment('b', currency: 'EUR', value: 10),
            _investment('c', value: 10),
          ],
          totals: const [],
        ),
        preferred: Currency.usd,
      );
      expect(
        [for (final s in view.sections) s.currency],
        [Currency.usd, Currency.brl, Currency.eur],
      );
      // Without the server's totals they are summed.
      expect(view.sections.first.total.value, 10);
    });

    test('types in the order of the server, items by value, closed last', () {
      final portfolio = Portfolio(
        investments: [
          _investment('small', value: 100),
          _investment('closed', quantity: '0'),
          _investment('cdb', type: 'fixed_income', mode: 'value', value: 900),
          _investment('big', value: 500),
          _investment('also', value: 500, name: 'Alpha'),
        ],
        totals: [
          InvestmentTotal.fromJson({
            'currency': 'BRL',
            'value': 2000,
            'invested': 0,
            'contributed': 0,
            'unrealizedGain': 0,
            'realizedGain': 0,
            'income': 0,
            'fees': 0,
            'totalReturn': 0,
            'byType': [
              {'type': 'stock', 'value': 1100},
              {'type': 'fixed_income', 'value': 900},
            ],
          }),
        ],
      );
      final section = PortfolioView.build(portfolio).sections.single;
      expect(
        [for (final g in section.groups) g.type],
        [InvestmentType.stock, InvestmentType.fixedIncome],
      );
      expect(
        [for (final i in section.groups.first.items) i.name],
        ['Alpha', 'big', 'small', 'closed'],
      );
      expect(section.groups.first.value, 1100);
      expect(
        [for (final p in section.allocation) (p.type, p.share)],
        [(InvestmentType.stock, 0.55), (InvestmentType.fixedIncome, 0.45)],
      );
    });

    test('an empty portfolio and the cap', () {
      expect(PortfolioView.build(Portfolio.empty).isEmpty, isTrue);
      expect(PortfolioView.build(Portfolio.empty).canCreate, isTrue);
      final full = PortfolioView.build(
        Portfolio(
          investments: [for (var i = 0; i < 200; i++) _investment('$i')],
          totals: const [],
        ),
      );
      expect(full.canCreate, isFalse);
    });
  });
}
