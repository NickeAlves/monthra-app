import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart' show immutable;
import 'package:intl/intl.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/core/money/money_format.dart';

/// A quantity or a price of the investments API (server `domain.Quantity`
/// and `domain.Price`): a non-negative decimal with up to 8 places, up to
/// 10^10, that travels as a string (`"0.5"`, `"38.42"`), never as a JSON
/// number. Held in 10^-8 units as a [BigInt]: on the web an `int` is a
/// double and loses digits past 2^53, and the scale reaches 10^18.
@immutable
final class FixedDecimal implements Comparable<FixedDecimal> {
  const new _(this.scaled);

  /// The value in 10^-8 units: `"0.5"` is 50 000 000.
  final BigInt scaled;

  /// How many decimal places it holds (server `domain.FixedDecimals`).
  static const int decimals = 8;

  static final BigInt _one = BigInt.from(100000000);

  /// The largest quantity or price: 10^10 units.
  static final FixedDecimal max = FixedDecimal._(
    BigInt.from(10000000000) * _one,
  );

  static final FixedDecimal zero = FixedDecimal._(BigInt.zero);

  /// The API's shape (server `fixedPattern`).
  static final RegExp _wire = RegExp(r'^[0-9]{1,11}(\.[0-9]{1,8})?$');

  /// [wire] as the API writes it, or null when it is not such a decimal.
  /// It may be past [max]: compare before sending.
  static FixedDecimal? tryParse(String? wire) {
    if (wire == null || !_wire.hasMatch(wire)) return null;
    final dot = wire.indexOf('.');
    final whole = dot < 0 ? wire : wire.substring(0, dot);
    final frac = dot < 0 ? '' : wire.substring(dot + 1);
    return FixedDecimal._(
      BigInt.parse(whole) * _one + BigInt.parse(frac.padRight(decimals, '0')),
    );
  }

  /// What a person typed: digits with one decimal separator, a comma or a
  /// point whatever the language (a keypad's decimal key follows the
  /// device's region). Null when it is empty or not such a number.
  static FixedDecimal? tryParseInput(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return null;
    return tryParse(trimmed.replaceAll(',', '.'));
  }

  bool get isZero => scaled == BigInt.zero;

  /// Past [max]: the server answers `out_of_range`.
  bool get isTooLarge => this > max;

  /// The API's string, without trailing zeros (server `formatFixed`):
  /// `"0.5"`, `"12"`, `"0.00000001"`.
  String toWire() {
    final whole = scaled ~/ _one;
    final frac = _fraction();
    return frac.isEmpty ? '$whole' : '$whole.$frac';
  }

  // The decimal places, trailing zeros dropped ("" for a whole number).
  String _fraction() => (scaled % _one)
      .toString()
      .padLeft(decimals, '0')
      .replaceFirst(RegExp(r'0+$'), '');

  /// The number in [locale], grouped, with every decimal place it has and
  /// at least [minDecimals]: `1.234,5` in pt-BR, `1,234.5` in en-US.
  String format(Locale locale, {int minDecimals = 0}) {
    final tag = _tag(locale);
    final pattern = NumberFormat.decimalPattern(tag);
    // At most 10^10 units: a double holds the whole part exactly.
    final whole = pattern.format((scaled ~/ _one).toInt());
    final frac = _fraction().padRight(minDecimals, '0');
    return frac.isEmpty ? whole : '$whole${pattern.symbols.DECIMAL_SEP}$frac';
  }

  /// The number as a field shows it to be edited: no grouping, the
  /// language's decimal separator (`38,42` in pt-BR), which
  /// [tryParseInput] reads back.
  String toInput(Locale locale) => toWire().replaceFirst(
    '.',
    NumberFormat.decimalPattern(_tag(locale)).symbols.DECIMAL_SEP,
  );

  /// A unit price in [currency], with its symbol and at least the
  /// currency's decimals: `R$ 38,42`, `US$ 0,00001234`.
  String formatPrice(Currency currency, Locale locale) {
    final tag = _tag(locale);
    final money = NumberFormat.currency(
      locale: tag,
      name: currency.code,
      symbol: MoneyFormat.symbol(currency, tag),
      decimalDigits: currency.decimalDigits,
    );
    final zeros = '0' * currency.decimalDigits;
    final sep = money.symbols.DECIMAL_SEP;
    // The whole part as money (`R$ 38,00`), then its decimal places swapped
    // for the price's: the symbol keeps its side and spacing.
    final shown = money.format((scaled ~/ _one).toInt());
    final frac = _fraction().padRight(currency.decimalDigits, '0');
    final at = shown.lastIndexOf('$sep$zeros');
    if (at < 0) return shown;
    return shown.replaceRange(at, at + sep.length + zeros.length, '$sep$frac');
  }

  static String _tag(Locale locale) => Intl.verifiedLocale(
    Intl.canonicalizedLocale(locale.toLanguageTag()),
    NumberFormat.localeExists,
    onFailure: (_) => MoneyFormat.fallbackLocale,
  )!;

  @override
  int compareTo(FixedDecimal other) => scaled.compareTo(other.scaled);

  bool operator >(FixedDecimal other) => scaled > other.scaled;

  bool operator <(FixedDecimal other) => scaled < other.scaled;

  @override
  bool operator ==(Object other) =>
      other is FixedDecimal && other.scaled == scaled;

  @override
  int get hashCode => scaled.hashCode;

  @override
  String toString() => toWire();
}

/// The trade figures the server derives, done the same way (server
/// `Quantity.Value`, rounding half up).
abstract final class TradeMath {
  // A quantity times a price is in 10^-16 major units: 10^-14 cents.
  static final BigInt _centsPerScaledSquared = BigInt.from(10).pow(14);

  static final BigInt _maxAmount = BigInt.from(MoneyFormat.maxMinor);

  /// What [quantity] units cost at [price], in minor units rounded half
  /// up, or null past the API's largest amount.
  static int? amountOf(FixedDecimal quantity, FixedDecimal price) {
    final n = quantity.scaled * price.scaled;
    final cents = (n + (_centsPerScaledSquared >> 1)) ~/ _centsPerScaledSquared;
    return cents > _maxAmount ? null : cents.toInt();
  }

  /// The unit price when [quantity] units cost [amount] minor units,
  /// rounded half up to 8 places (server `PriceOf`): a recorded trade's
  /// price for the form. Null past the largest price or for no units.
  static FixedDecimal? priceOf(int amount, FixedDecimal quantity) {
    if (quantity.isZero || amount < 0) return null;
    final n = BigInt.from(amount) * _centsPerScaledSquared;
    final p = (n + (quantity.scaled >> 1)) ~/ quantity.scaled;
    final price = FixedDecimal._(p);
    return price.isTooLarge ? null : price;
  }
}
