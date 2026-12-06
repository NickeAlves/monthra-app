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

/// A row of a list: a recorded transaction, or an occurrence a recurrence
/// will still record (`projected`, from `UpcomingOccurrence.asTransaction`).
typedef ListEntry = ({Transaction transaction, bool projected});

DateTime _dayOf(Transaction t) =>
    DateTime(t.date.year, t.date.month, t.date.day);

/// [recorded] (newest day first, as the API pages them) with [projected]
/// (newest day first too) in between, by day; within a day the recorded
/// ones come first. While pages remain to read (not [complete]), a
/// projected entry older than the oldest recorded one read is left out:
/// recorded ones of its day may still come, and every day shown stays
/// whole (so its balance is right, see [endOfDayBalances]).
List<ListEntry> mergeScheduled(
  List<Transaction> recorded,
  List<Transaction> projected, {
  required bool complete,
}) {
  final oldest = complete ? null : recorded.lastOrNull;
  final kept = [
    for (final t in projected)
      if (oldest == null || !_dayOf(t).isBefore(_dayOf(oldest))) t,
  ];
  final out = <ListEntry>[];
  var i = 0;
  var j = 0;
  while (i < recorded.length || j < kept.length) {
    final takeProjected =
        i == recorded.length ||
        (j < kept.length && _dayOf(kept[j]).isAfter(_dayOf(recorded[i])));
    out.add(
      takeProjected
          ? (transaction: kept[j++], projected: true)
          : (transaction: recorded[i++], projected: false),
    );
  }
  return out;
}

/// What the [projected] occurrences will still charge to card [cardId]'s
/// invoice [month]: its expenses and the transfers out of it that fall on
/// that invoice (a payment to the card is not a charge).
int projectedCharges(
  Iterable<Transaction> projected,
  String cardId,
  YearMonth month,
) => projected
    .where(
      (t) =>
          t.accountId == cardId &&
          t.invoiceMonth == month &&
          (t.kind == TransactionKind.expense || t.isTransfer),
    )
    .fold(0, (sum, t) => sum + t.amount);

/// [recorded] (newest day first, as the API lists them) and [projected]
/// (earliest first, as `GET /recurrences/upcoming` answers) as one list,
/// the earliest day first; within a day the recorded ones come first.
List<ListEntry> chronological(
  List<Transaction> recorded,
  List<Transaction> projected,
) {
  final rows = [
    for (final t in recorded.reversed) (transaction: t, projected: false),
    for (final t in projected) (transaction: t, projected: true),
  ];
  final order = {for (final (i, e) in rows.indexed) e.transaction.id: i};
  return rows..sort((a, b) {
    final byDay = _dayOf(a.transaction).compareTo(_dayOf(b.transaction));
    if (byDay != 0) return byDay;
    if (a.projected != b.projected) return a.projected ? 1 : -1;
    return order[a.transaction.id]!.compareTo(order[b.transaction.id]!);
  });
}

/// [entries] by civil day, in their order (newest day first).
List<({DateTime day, List<ListEntry> items})> groupEntriesByDay(
  Iterable<ListEntry> entries,
) {
  final out = <({DateTime day, List<ListEntry> items})>[];
  for (final e in entries) {
    final day = _dayOf(e.transaction);
    final last = out.lastOrNull;
    if (last != null && last.day == day) {
      last.items.add(e);
    } else {
      out.add((day: day, items: [e]));
    }
  }
  return out;
}

/// Account [accountId]'s balance at the end of each day of [items]
/// (newest first, as `GET /transactions` lists them, the projected ones
/// merged in by [mergeScheduled]), given [closing], its balance at the end
/// of the last day they cover: each day's is [closing] less what the later
/// days moved there ([Transaction.signedFor]). Every day listed is right
/// while more pages are still to come, since the later days are all in.
Map<DateTime, int> endOfDayBalances(
  Iterable<Transaction> items, {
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
