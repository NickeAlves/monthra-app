import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'data_revision.g.dart';

/// What the server answers about the person's finances, by group of reads
/// that go stale together.
enum DataSet {
  /// The accounts, with their balances today.
  accounts,

  /// An account's balance on another day (a statement's edges).
  statements,

  /// The cards' invoices.
  invoices,

  /// The recorded transactions and their tags.
  transactions,

  /// The recurrences and the occurrences they will still record.
  recurrences,

  /// The dashboard's figures.
  summary,

  /// The budgets, with what was spent and is scheduled.
  budgets,

  /// The categories: names, icons, colors. The other answers name a
  /// category by id only.
  categories,

  /// The portfolio and its movements.
  investments;

  /// What a transaction can move, whatever its kind.
  static const Set<DataSet> ledger = {
    accounts,
    statements,
    invoices,
    transactions,
    summary,
    budgets,
  };
}

/// Counts the writes that changed each [DataSet]. A screen that writes
/// calls [DataRevision.bump] with what the write can change once the
/// server answered; a provider watches its own set (`select((r) =>
/// r[DataSet.accounts])`) and reads again. Writers and readers never
/// import each other (the dashboard reads the accounts feature, which
/// writes), and a read that no screen holds anymore is simply dropped.
///
/// A write names every set whose answer it can change on the server, and
/// the wider choice when in doubt: a read too many costs a request, one
/// missing shows a stale total. `test/features/data_effects_test.dart`
/// lists the effects of every write.
@Riverpod(keepAlive: true)
class DataRevision extends _$DataRevision {
  @override
  Map<DataSet, int> build() => const {};

  void bump(Set<DataSet> changed) =>
      state = {...state, for (final set in changed) set: (state[set] ?? 0) + 1};
}
