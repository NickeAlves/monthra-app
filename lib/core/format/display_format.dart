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

  /// `dez. de 2026`, a month inside a sentence or a chip.
  String monthCompact(YearMonth month) =>
      DateFormat.yMMM(_tag).format(month.firstDay);

  /// `nov.`, under a chart's bar.
  String monthShort(YearMonth month) =>
      DateFormat.MMM(_tag).format(month.firstDay);

  /// `23 de nov. de 2026`.
  String day(DateTime day) => DateFormat.yMMMd(_tag).format(day);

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
}
