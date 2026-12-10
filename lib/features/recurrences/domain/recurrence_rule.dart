import 'package:flutter/foundation.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/features/recurrences/data/models/recurrence.dart';

/// The server's simplified RRULE (`internal/domain/recurrence.go`): every
/// [interval] days, weeks, months or years from [start], through [end]
/// (included) when set. Occurrences count from [start], so a monthly rule
/// from January 31 falls on February 28 and on March 31 again, and a
/// yearly one from February 29 on February 28 of common years. Days are
/// civil days (local midnight). It previews a rule in the form; what is
/// shown as created or projected comes from the server.
@immutable
final class RecurrenceRule {
  const new({
    required this.frequency,
    required this.interval,
    required this.start,
    this.end,
  });

  final RecurrenceFrequency frequency;
  final int interval;
  final DateTime start;
  final DateTime? end;

  /// The last day the API takes.
  static final DateTime maxDate = YearMonth.max.day(31);

  /// Occurrence [k] (from 0, [start]), ignoring [end].
  DateTime nth(int k) {
    final n = k * interval;
    return switch (frequency) {
      RecurrenceFrequency.daily => DateTime(
        start.year,
        start.month,
        start.day + n,
      ),
      RecurrenceFrequency.weekly => DateTime(
        start.year,
        start.month,
        start.day + 7 * n,
      ),
      RecurrenceFrequency.monthly => _monthsLater(n),
      // The server's default branch is yearly.
      RecurrenceFrequency.yearly ||
      RecurrenceFrequency.unknown => _monthsLater(12 * n),
    };
  }

  DateTime _monthsLater(int months) =>
      YearMonth.of(start).addMonths(months).day(start.day);

  /// The first occurrence on or after [day], or null when none is left
  /// (past [end], or past [maxDate]).
  DateTime? nextOn(DateTime day) {
    var k = 0;
    if (start.isBefore(day)) {
      switch (frequency) {
        case RecurrenceFrequency.daily || RecurrenceFrequency.weekly:
          final step = frequency == RecurrenceFrequency.weekly
              ? 7 * interval
              : interval;
          k = (_daysBetween(start, day) + step - 1) ~/ step;
        case RecurrenceFrequency.monthly ||
            RecurrenceFrequency.yearly ||
            RecurrenceFrequency.unknown:
          final step = frequency == RecurrenceFrequency.monthly
              ? interval
              : 12 * interval;
          // Occurrence k falls in month start + k*step; the one in day's
          // month (or the last before it) may still come before day.
          k = YearMonth.of(start).monthsUntil(YearMonth.of(day)) ~/ step;
          if (nth(k).isBefore(day)) k++;
      }
    }
    final next = nth(k);
    final end = this.end;
    if (maxDate.isBefore(next) || (end != null && end.isBefore(next))) {
      return null;
    }
    return next;
  }

  /// Up to [count] occurrences on or after [from], the earliest first.
  List<DateTime> take(DateTime from, int count) {
    final out = <DateTime>[];
    var next = nextOn(from);
    while (next != null && out.length < count) {
      out.add(next);
      next = nextOn(DateTime(next.year, next.month, next.day + 1));
    }
    return out;
  }

  /// The end the server stores for a rule ending after [count]
  /// occurrences: the last of them.
  DateTime endAfter(int count) => nth(count - 1);

  static int _daysBetween(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
}
