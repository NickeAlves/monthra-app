import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/core/money/money_format.dart';

/// The dashboard's numbers and dates in the UI locale.
@immutable
final class DisplayFormat {
  const new _(this.locale);

  factory of(BuildContext context) =>
      DisplayFormat._(Localizations.localeOf(context));

  final Locale locale;

  String get _tag => locale.toLanguageTag();

  String money(
    int minor,
    Currency currency, {
    MoneySign sign = MoneySign.auto,
  }) => MoneyFormat.format(minor, currency, locale, sign: sign);

  /// An axis amount, rounded and without a symbol (`8,5 mil`).
  String axis(double minor) => MoneyFormat.compact(minor.round(), locale);

  /// `Novembro de 2026`, as a label of its own (sentence case).
  String month(YearMonth month) => toBeginningOfSentenceCase(
    DateFormat.yMMMM(_tag).format(month.firstDay),
    _tag,
  );

  /// `novembro de 2026` (`November 2026`), a month inside a sentence.
  String monthInline(YearMonth month) =>
      DateFormat.yMMMM(_tag).format(month.firstDay);

  /// `dez. de 2026`, a month inside a sentence or a chip.
  String monthCompact(YearMonth month) =>
      DateFormat.yMMM(_tag).format(month.firstDay);

  /// `nov.`, under a chart's bar.
  String monthShort(YearMonth month) =>
      DateFormat.MMM(_tag).format(month.firstDay);

  /// `23 de nov. de 2026`.
  String day(DateTime day) => DateFormat.yMMMd(_tag).format(day);

  /// `23 de nov.`: a day of no year in particular (a yearly rule's).
  String dayMonth(DateTime day) => DateFormat.MMMd(_tag).format(day);

  /// `10 de dez.` in [today]'s year, else `10 de dez. de 2027`.
  String dayShort(DateTime day, {required DateTime today}) =>
      day.year == today.year ? dayMonth(day) : this.day(day);

  /// `domingo`, `Sunday`: the weekday's name, as the language writes it.
  String weekday(DateTime day) => DateFormat.EEEE(_tag).format(day);

  /// `qua., 3 de dez.`, a list's day heading; with the year
  /// (`qua., 3 de dez. de 2025`) when [withYear].
  String weekdayDay(DateTime day, {bool withYear = false}) =>
      toBeginningOfSentenceCase(
        (withYear ? DateFormat.yMMMEd(_tag) : DateFormat.MMMEd(_tag)).format(
          day,
        ),
        _tag,
      );

  /// `18%` (`18 %` in es-ES) for a share from 0 to 1.
  String percent(double share) =>
      NumberFormat.percentPattern(_tag).format(share);

  /// `+12,34%` (`−3,50 %` in es-ES): a return, with two decimal places and
  /// its sign (none on zero), the minus typographic like amounts'.
  String signedPercent(double share) {
    final body = NumberFormat.decimalPercentPattern(
      locale: _tag,
      decimalDigits: 2,
    ).format(share.abs());
    if (share > 0) return '+$body';
    if (share < 0) return '${MoneyFormat.minus}$body';
    return body;
  }
}
