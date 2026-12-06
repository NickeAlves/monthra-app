import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';

/// How a purchase of `total` in `count` installments splits, as the
/// server does it (monthra-server `internal/domain/installment.go`): each
/// installment is `total ~/ count`, the first also takes what is left
/// over; installment *i* falls on the purchase day plus *i*-1 months (a
/// day past the end of a shorter month is its last day).
final class InstallmentPlan {
  const new _(this.amounts, this.dates);

  /// The plan of [total] in [count] parts from [day]; null when the
  /// server would refuse it (fewer cents than parts, or a count outside
  /// 2 to 48).
  static InstallmentPlan? split(int total, int count, DateTime day) {
    if (count < TransactionLimits.minInstallments ||
        count > TransactionLimits.maxInstallments ||
        total < count) {
      return null;
    }
    final each = total ~/ count;
    final first = YearMonth.of(day);
    return InstallmentPlan._(
      [total - each * (count - 1), for (var i = 1; i < count; i++) each],
      [for (var i = 0; i < count; i++) first.addMonths(i).day(day.day)],
    );
  }

  final List<int> amounts;
  final List<DateTime> dates;

  int get count => amounts.length;

  /// What each installment after the first comes to.
  int get each => amounts.last;

  /// What the first one comes to (the leftover cents included).
  int get first => amounts.first;
}

/// How far a change to [before] may reach, in the order a question offers
/// them; outside a series, [TransactionScope.only] alone. Mirrors the
/// server's `ApplyInScope`:
///
/// - a purchase stays on one account, so moving an installment's account
///   takes the whole purchase;
/// - an occurrence's day and invoice belong to it (the rule gives the
///   days), so changing them reaches that occurrence alone.
List<TransactionScope> allowedScopes(
  Transaction before,
  TransactionChanges changes,
) {
  const every = [
    TransactionScope.only,
    TransactionScope.future,
    TransactionScope.all,
  ];
  if (before.installment != null) {
    return changes.accountId != null ? const [TransactionScope.all] : every;
  }
  if (before.recurrence != null) {
    final ownDay =
        changes.date != null ||
        (changes.invoiceMonth != null && changes.accountId == null) ||
        (changes.toInvoiceMonth != null && changes.toAccountId == null);
    return ownDay ? const [TransactionScope.only] : every;
  }
  return const [TransactionScope.only];
}

/// The transactions of a list by civil day, in the list's order (newest
/// day first, as the API answers).
List<({DateTime day, List<Transaction> items})> groupByDay(
  Iterable<Transaction> transactions,
) {
  final out = <({DateTime day, List<Transaction> items})>[];
  for (final t in transactions) {
    final day = DateTime(t.date.year, t.date.month, t.date.day);
    final last = out.lastOrNull;
    if (last != null && last.day == day) {
      last.items.add(t);
    } else {
      out.add((day: day, items: [t]));
    }
  }
  return out;
}

/// Account [accountId]'s balance at the end of each day of [items]
/// (newest first, as `GET /transactions` lists them), given [closing], its
/// balance at the end of the last day they cover: each day's is [closing]
/// less what the later days moved there ([Transaction.signedFor]). Every
/// day listed is right while more pages are still to come, since the
/// later days are all in.
Map<DateTime, int> endOfDayBalances(
  List<Transaction> items, {
  required String accountId,
  required int closing,
}) {
  final balances = <DateTime, int>{};
  var running = closing;
  for (final t in items) {
    balances.putIfAbsent(
      DateTime(t.date.year, t.date.month, t.date.day),
      () => running,
    );
    running -= t.signedFor(accountId);
  }
  return balances;
}
