import 'package:flutter/foundation.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/features/recurrences/data/models/recurrence.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';

/// Days in an average month of the Gregorian calendar (365.2425 / 12).
const double _daysPerMonth = 365.2425 / 12;

/// What [recurrence] amounts to in an average month, in minor units of its
/// currency, rounded half away from zero: a weekly expense counts about
/// 4.35 times, a yearly one a twelfth. An approximation for the page's
/// totals; zero for a frequency this build does not know.
int monthlyEquivalent(Recurrence recurrence) {
  final interval = recurrence.interval < 1 ? 1 : recurrence.interval;
  final perMonth = switch (recurrence.frequency) {
    RecurrenceFrequency.daily => _daysPerMonth / interval,
    RecurrenceFrequency.weekly => _daysPerMonth / 7 / interval,
    RecurrenceFrequency.monthly => 1 / interval,
    RecurrenceFrequency.yearly => 1 / (12 * interval),
    RecurrenceFrequency.unknown => 0.0,
  };
  return (recurrence.amount * perMonth).round();
}

/// The monthly equivalent of the active recurring expenses and income in
/// one currency (never converted or added across currencies).
@immutable
final class RecurringTotals {
  const new({
    required this.currency,
    required this.expense,
    required this.income,
  });

  final Currency currency;
  final int expense;
  final int income;
}

/// The recurrences page's content: the active ones by kind, each sorted by
/// its next occurrence, the ended ones apart (the latest end first), and
/// the monthly totals by currency (the preferred one first, then
/// alphabetical; transfers left out, as they move the person's own money).
@immutable
final class RecurrencesView {
  const new({
    required this.expense,
    required this.income,
    required this.transfer,
    required this.ended,
    required this.totals,
    required this.total,
  });

  factory build(List<Recurrence> recurrences, {Currency? preferred}) {
    final byKind = <TransactionKind, List<Recurrence>>{};
    final ended = <Recurrence>[];
    final expense = <Currency, int>{};
    final income = <Currency, int>{};
    for (final r in recurrences) {
      if (!r.active) {
        ended.add(r);
        continue;
      }
      (byKind[r.kind] ??= []).add(r);
      switch (r.kind) {
        case TransactionKind.expense:
          expense[r.currency] =
              (expense[r.currency] ?? 0) + monthlyEquivalent(r);
        case TransactionKind.income:
          income[r.currency] = (income[r.currency] ?? 0) + monthlyEquivalent(r);
        case TransactionKind.transfer || TransactionKind.unknown:
          break;
      }
    }
    int byNext(Recurrence a, Recurrence b) =>
        a.nextDate!.compareTo(b.nextDate!);
    final currencies = {...expense.keys, ...income.keys}.toList()
      ..sort((a, b) {
        if (a == preferred) return -1;
        if (b == preferred) return 1;
        return a.code.compareTo(b.code);
      });
    List<Recurrence> active(TransactionKind kind) =>
        List.unmodifiable((byKind[kind] ?? <Recurrence>[])..sort(byNext));
    return RecurrencesView(
      expense: active(TransactionKind.expense),
      income: active(TransactionKind.income),
      transfer: active(TransactionKind.transfer),
      ended: List.unmodifiable(
        ended..sort((a, b) {
          final aEnd = a.endDate ?? a.lastDate ?? a.startDate;
          final bEnd = b.endDate ?? b.lastDate ?? b.startDate;
          return bEnd.compareTo(aEnd);
        }),
      ),
      totals: [
        for (final currency in currencies)
          RecurringTotals(
            currency: currency,
            expense: expense[currency] ?? 0,
            income: income[currency] ?? 0,
          ),
      ],
      total: recurrences.length,
    );
  }

  final List<Recurrence> expense;
  final List<Recurrence> income;
  final List<Recurrence> transfer;
  final List<Recurrence> ended;
  final List<RecurringTotals> totals;

  /// Every recurrence held, ended ones included: the server's count for
  /// its cap.
  final int total;

  bool get isEmpty => total == 0;

  /// Whether another recurrence fits under the server's cap.
  bool get canCreate => total < RecurrenceLimits.maxRecurrences;
}
