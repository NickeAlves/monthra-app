import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/features/investments/domain/fixed_decimal.dart';

FixedDecimal d(String wire) => FixedDecimal.tryParse(wire)!;

void main() {
  const pt = Locale('pt', 'BR');
  const en = Locale('en', 'US');
  const es = Locale('es', 'ES');

  group('the API shape', () {
    test('reads and writes like the server, without trailing zeros', () {
      expect(d('0.5').toWire(), '0.5');
      expect(d('12').toWire(), '12');
      expect(d('12.50000000').toWire(), '12.5');
      expect(d('0.00000001').toWire(), '0.00000001');
      expect(d('0.00000001').scaled, BigInt.one);
      expect(d('10000000000').toWire(), '10000000000');
    });

    test('refuses what the server refuses', () {
      for (final bad in [
        '',
        '-1',
        '1e3',
        '1,5',
        '1.',
        '.5',
        '1.123456789',
        '123456789012',
        ' 1',
      ]) {
        expect(FixedDecimal.tryParse(bad), isNull, reason: bad);
      }
    });

    test('tells a value past the largest one', () {
      expect(d('10000000000').isTooLarge, isFalse);
      expect(d('10000000000.00000001').isTooLarge, isTrue);
      expect(d('0').isZero, isTrue);
    });

    test('keeps every digit past what a double holds', () {
      expect(d('99999999999.99999999').toWire(), '99999999999.99999999');
    });
  });

  group('typed input', () {
    test('takes a comma or a point as the decimal separator', () {
      expect(FixedDecimal.tryParseInput('38,42'), d('38.42'));
      expect(FixedDecimal.tryParseInput('38.42'), d('38.42'));
      expect(FixedDecimal.tryParseInput(' 7 '), d('7'));
      expect(FixedDecimal.tryParseInput(''), isNull);
      expect(FixedDecimal.tryParseInput('1.234,5'), isNull);
    });

    test('shows a value to edit in the language, read back the same', () {
      expect(d('38.42').toInput(pt), '38,42');
      expect(d('38.42').toInput(en), '38.42');
      expect(d('1234.5').toInput(pt), '1234,5');
      expect(FixedDecimal.tryParseInput(d('0.123').toInput(es)), d('0.123'));
    });
  });

  group('display', () {
    test('groups the whole part and keeps every decimal place', () {
      expect(d('1234.5').format(pt), '1.234,5');
      expect(d('1234.5').format(en), '1,234.5');
      expect(d('0.00012').format(pt), '0,00012');
      expect(d('10').format(pt), '10');
      expect(d('10').format(pt, minDecimals: 2), '10,00');
    });

    test('a price shows the symbol and at least the cents', () {
      String price(String wire, Currency c, Locale l) =>
          d(wire).formatPrice(c, l).replaceAll(' ', ' ');
      expect(price('38.42', Currency.brl, pt), r'R$ 38,42');
      expect(price('38', Currency.brl, pt), r'R$ 38,00');
      expect(price('0.00001234', Currency.usd, pt), r'US$ 0,00001234');
      expect(price('1234.5', Currency.usd, en), r'$1,234.50');
      expect(price('41.5', Currency.eur, es), '41,50 €');
    });
  });

  group('trade math (server Quantity.Value and PriceOf)', () {
    test('a total rounds half up to the cent', () {
      expect(TradeMath.amountOf(d('10'), d('38.42')), 38420);
      expect(TradeMath.amountOf(d('3'), d('0.005')), 2); // 1.5 cents
      expect(TradeMath.amountOf(d('1'), d('0.004')), 0);
      expect(TradeMath.amountOf(d('0.05'), d('360000')), 1800000);
      expect(TradeMath.amountOf(d('0.12345678'), d('1.23456789')), 15);
    });

    test('a total past the largest amount is null', () {
      // 10^10 units at 10 = 10^11 major units: the largest amount.
      expect(TradeMath.amountOf(d('10000000000'), d('10')), 10000000000000);
      expect(TradeMath.amountOf(d('10000000000'), d('10.01')), isNull);
    });

    test('a unit price comes back from a recorded total', () {
      expect(TradeMath.priceOf(38420, d('10')), d('38.42'));
      expect(TradeMath.priceOf(43201, d('11')), d('39.27363636'));
      expect(TradeMath.priceOf(100, d('0')), isNull);
      // Round trip: the total the price gives is the one recorded.
      final p = TradeMath.priceOf(12807, d('3'))!;
      expect(TradeMath.amountOf(d('3'), p), 12807);
    });
  });
}
