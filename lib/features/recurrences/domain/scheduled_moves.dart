import 'package:monthra/features/recurrences/data/models/recurrence.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';

/// What the active [recurrences] will still move on account [accountId]
/// on the days after [after] through [through] (both civil days): each
/// occurrence from its recurrence's `nextDate` on (the server records what
/// is due up to today, so the rest is projected), walked with the rule the
/// server uses ([Recurrence.rule]) and signed as the balances count a
/// transaction ([Transaction.signedFor]: income in, expense and transfer
/// out, a transfer's destination gets what arrives). Counted here rather
/// than from `GET /recurrences/upcoming`, whose answer stops at 1000
/// occurrences.
int scheduledMoves(
  Iterable<Recurrence> recurrences,
  String accountId, {
  required DateTime after,
  required DateTime through,
}) {
  final first = DateTime(after.year, after.month, after.day + 1);
  var sum = 0;
  for (final r in recurrences) {
    final next = r.nextDate;
    final leg = _legOn(r, accountId);
    if (next == null || leg == 0) continue;
    final rule = r.rule;
    var day = rule.nextOn(next.isAfter(first) ? next : first);
    while (day != null && !day.isAfter(through)) {
      sum += leg;
      day = rule.nextOn(DateTime(day.year, day.month, day.day + 1));
    }
  }
  return sum;
}

/// What one occurrence of [r] moves on account [id] (zero when it does not
/// touch it), as [Transaction.signedFor].
int _legOn(Recurrence r, String id) {
  if (r.accountId == id) {
    return switch (r.kind) {
      TransactionKind.income => r.amount,
      TransactionKind.expense || TransactionKind.transfer => -r.amount,
      TransactionKind.unknown => 0,
    };
  }
  if (r.isTransfer && r.toAccountId == id) return r.toAmount ?? r.amount;
  return 0;
}
