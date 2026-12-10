import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/core/network/api_problem.dart';
import 'package:monthra/features/investments/data/investments_api.dart';
import 'package:monthra/features/investments/data/models/investment.dart';
import 'package:monthra/features/investments/data/models/investment_drafts.dart';
import 'package:monthra/features/investments/domain/fixed_decimal.dart';

import '../../helpers/fake_api.dart';
import '../../helpers/finance_fixtures.dart';
import '../../helpers/investment_store.dart';
import '../../helpers/profile_server.dart';

void main() {
  late ProfileServer server;
  late InvestmentsApi api;

  setUp(() {
    server = ProfileServer(portfolio: demoPortfolio());
    api = InvestmentsApi(fakeApi(server.adapter).api);
  });

  test('the portfolio with positions rebuilt like the server', () async {
    final portfolio = await api.portfolio();

    expect(portfolio.investments.map((i) => i.id), [
      'inv-petr',
      'inv-cdb',
      'inv-voo',
      'inv-btc',
    ]);
    final petr = portfolio.investments.first.position;
    // 15 bought, 4 sold: 11 at the last quote, R$ 41,50.
    expect(petr.quantity, '11');
    expect(petr.value, 45650);
    expect(petr.invested, 43201);
    expect(petr.contributed, 58910);
    expect(petr.averagePrice, '39.27363636');
    expect(petr.realizedGain, 1191);
    expect(petr.income, 1250);
    expect(petr.totalReturn, 4890);
    expect(petr.returnBps, 830);
    final btc = portfolio.investments.last.position;
    expect(btc.isClosed, isTrue);
    expect(btc.realizedGain, 300000);
    expect(portfolio.totals.map((t) => t.currency), [
      Currency.brl,
      Currency.usd,
    ]);
    final brl = portfolio.totals.first;
    expect(brl.value, 569106);
    expect(brl.returnBps, 1595);
    expect(brl.byType.map((t) => (t.type, t.value)), [
      (InvestmentType.fixedIncome, 523456),
      (InvestmentType.stock, 45650),
      (InvestmentType.crypto, 0),
    ]);
  });

  test('movements come a page at a time, newest first', () async {
    final page = await api.movements('inv-petr');

    final sent = server.adapter.sent.single;
    expect(sent.path, '/api/v1/investments/inv-petr/movements');
    expect(sent.query, {'limit': '50'});
    expect(page.items.map((m) => m.id), [
      'mov-5',
      'mov-4',
      'mov-3',
      'mov-2',
      'mov-1',
    ]);
    expect(page.nextCursor, isNull);

    final sales = await api.movements('inv-petr', type: MovementType.sell);
    expect(server.adapter.sent.last.query, {'type': 'sell', 'limit': '50'});
    expect(sales.items.single.id, 'mov-3');
  });

  test("a movement goes with the reader's day and its shape only", () async {
    final saved = await api.createMovement(
      'inv-petr',
      MovementDraft(
        type: MovementType.buy,
        mode: InvestmentMode.units,
        values: MovementValues(
          date: DateTime(2026, 11, 23),
          quantity: FixedDecimal.tryParse('2'),
          price: FixedDecimal.tryParse('41.5'),
          amount: 8300,
          fees: 0,
          categoryId: 'ignored',
        ),
      ),
      today: testNow,
    );

    final sent = server.adapter.sent.single;
    expect(sent.query, {'asOf': '2026-11-23'});
    expect(sent.data, {
      'type': 'buy',
      'date': '2026-11-23',
      'quantity': '2',
      'amount': 8300,
    });
    expect(saved.type, MovementType.buy);
  });

  test('a sale beyond the position is refused on quantity', () async {
    await expectLater(
      api.createMovement(
        'inv-petr',
        MovementDraft(
          type: MovementType.sell,
          mode: InvestmentMode.units,
          values: MovementValues(
            date: DateTime(2026, 11, 23),
            quantity: FixedDecimal.tryParse('12'),
            amount: 50000,
          ),
        ),
        today: testNow,
      ),
      throwsA(
        isA<ApiProblemException>().having(
          (e) => e.problem.codesOf('quantity'),
          'quantity codes',
          ['exceeds_position'],
        ),
      ),
    );
  });

  test('deleting a buy a later sale needs is a 409', () async {
    await expectLater(
      api.deleteMovement('inv-btc', 'mov-9'),
      throwsA(
        isA<ApiProblemException>().having(
          (e) => e.code,
          'code',
          ProblemCode.exceedsPosition,
        ),
      ),
    );
    await api.deleteMovement('inv-petr', 'mov-5');
    expect(server.investments.movements.length, 9);
  });

  test('create, change and delete an investment', () async {
    final created = await api.create(
      const InvestmentDraft(
        name: 'Tesouro Selic',
        type: InvestmentType.fixedIncome,
        mode: InvestmentMode.value,
        currency: Currency.brl,
        accountId: 'acc-savings',
      ),
    );
    expect(created.accountId, 'acc-savings');
    expect(created.position.value, 0);

    final changed = await api.update(
      created.id,
      const InvestmentChanges(accountId: ''),
    );
    expect(changed.accountId, isNull);
    expect(server.adapter.sent.last.data, {'accountId': ''});

    await api.delete(created.id);
    await expectLater(
      api.update(created.id, const InvestmentChanges(name: 'x')),
      throwsA(
        isA<ApiProblemException>().having(
          (e) => e.code,
          'code',
          ProblemCode.notFound,
        ),
      ),
    );
  });

  test('an account in another currency is refused on accountId', () async {
    await expectLater(
      api.create(
        const InvestmentDraft(
          name: 'VOO',
          type: InvestmentType.etf,
          mode: InvestmentMode.units,
          currency: Currency.usd,
          accountId: 'acc-checking',
        ),
      ),
      throwsA(
        isA<ApiProblemException>().having(
          (e) => e.problem.codesOf('accountId'),
          'accountId codes',
          ['currency_mismatch'],
        ),
      ),
    );
  });
}
