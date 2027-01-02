import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:monthra/core/data/data_revision.dart';
import 'package:monthra/core/dates/clock.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/core/network/api_providers.dart';
import 'package:monthra/features/auth/application/auth_controller.dart';
import 'package:monthra/features/auth/application/auth_state.dart';
import 'package:monthra/features/recurrences/application/recurrences_providers.dart';
import 'package:monthra/features/recurrences/data/models/recurrence.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';
import 'package:monthra/features/transactions/data/transactions_api.dart';
import 'package:monthra/features/transactions/domain/transactions_query.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'transactions_providers.freezed.dart';
part 'transactions_providers.g.dart';

/// The pages of a [TransactionsFeed] read so far.
@freezed
abstract class TransactionsFeedState with _$TransactionsFeedState {
  const factory({
    required List<Transaction> items,

    /// Where the next page starts; null once the last one is in.
    required String? nextCursor,

    /// A next page is on its way.
    @Default(false) bool loadingMore,

    /// Why the last next page failed, until another one is asked for.
    ApiException? moreError,
  }) = _TransactionsFeedState;

  const new _();

  bool get hasMore => nextCursor != null;
}

/// The transactions [query] selects, a page (50) at a time: the first on
/// build, the next ones through [loadMore]. Reset when the signed-in
/// person changes and read again from the first page after a write that
/// changes transactions ([dataRevisionProvider]).
@Riverpod(retry: noProviderRetry)
class TransactionsFeed extends _$TransactionsFeed {
  @override
  Future<TransactionsFeedState> build(TransactionsQuery query) async {
    final userId = ref.watch(
      authControllerProvider.select((s) => s is SignedIn ? s.me.id : null),
    );
    ref.watch(dataRevisionProvider.select((r) => r[DataSet.transactions]));
    if (userId == null) {
      return const TransactionsFeedState(items: [], nextCursor: null);
    }
    final page = await ref
        .watch(transactionsApiProvider)
        .list(query, today: ref.read(clockProvider)());
    return TransactionsFeedState(
      items: page.items,
      nextCursor: page.nextCursor,
    );
  }

  /// Reads the next page, unless one is on its way, the last one is in or
  /// the first one is still loading. A failure stays in
  /// [TransactionsFeedState.moreError]; the pages read so far stay.
  Future<void> loadMore() async {
    final current = state.value;
    final cursor = current?.nextCursor;
    if (current == null ||
        cursor == null ||
        current.loadingMore ||
        state.isLoading) {
      return;
    }
    state = AsyncData(current.copyWith(loadingMore: true, moreError: null));
    final shown = state.value;
    try {
      final page = await ref
          .read(transactionsApiProvider)
          .list(query, cursor: cursor, today: ref.read(clockProvider)());
      // A write meanwhile read the first page again: this one is stale.
      if (!ref.mounted || !identical(state.value, shown)) return;
      state = AsyncData(
        current.copyWith(
          items: [...current.items, ...page.items],
          nextCursor: page.nextCursor,
          moreError: null,
        ),
      );
    } on ApiException catch (e) {
      if (!ref.mounted || !identical(state.value, shown)) return;
      state = AsyncData(current.copyWith(moreError: e));
    }
  }
}

/// The occurrences the recurrences will still record that [query] would
/// list, as transactions (newest first, like the feed; shown as
/// projected): the days of [TransactionsQuery.scheduledWindow], kept by
/// [TransactionsQuery.matches]. The filters apply here, so a new search
/// asks the server nothing. Empty, with no request, when none of the
/// query's days comes after today.
@Riverpod(retry: noProviderRetry)
Future<List<Transaction>> scheduledEntries(
  Ref ref,
  TransactionsQuery query,
) async {
  final now = ref.read(clockProvider)();
  final window = query.scheduledWindow(
    DateTime(now.year, now.month, now.day),
    horizonDays: RecurrenceLimits.maxUpcomingDays,
  );
  if (window == null) return const [];
  final occurrences = await ref.watch(
    upcomingBetweenProvider(window.from, window.to).future,
  );
  return [
    for (final o in occurrences.reversed)
      if (o.asTransaction() case final t when query.matches(t)) t,
  ];
}

/// The signed-in person's tags, most used first: the form's suggestions
/// and the filter's choices. Read again after a write; empty signed out.
@Riverpod(retry: noProviderRetry)
Future<List<TagUse>> transactionTags(Ref ref) {
  final userId = ref.watch(
    authControllerProvider.select((s) => s is SignedIn ? s.me.id : null),
  );
  ref.watch(dataRevisionProvider.select((r) => r[DataSet.transactions]));
  if (userId == null) return Future.value(const []);
  return ref.watch(transactionsApiProvider).tags();
}

/// The account of the last transaction written in this session: the
/// form's default for the next one. Forgotten with the signed-in person.
@Riverpod(keepAlive: true)
class LastTransactionAccount extends _$LastTransactionAccount {
  @override
  String? build() {
    ref.watch(
      authControllerProvider.select((s) => s is SignedIn ? s.me.id : null),
    );
    return null;
  }

  // A method, not a setter: it reads as an event of the writes.
  // ignore: use_setters_to_change_properties
  void remember(String accountId) => state = accountId;
}

/// The transaction writes of the screens. Each one tells the readers
/// ([dataRevisionProvider]) what it changed once the server answered. A
/// scope beyond the transaction itself changes the recurrence too, when
/// the series is one.
@Riverpod(keepAlive: true)
TransactionWrites transactionWrites(Ref ref) => TransactionWrites(
  api: ref.watch(transactionsApiProvider),
  written: (changed) => ref.read(dataRevisionProvider.notifier).bump(changed),
  usedAccount: (id) =>
      ref.read(lastTransactionAccountProvider.notifier).remember(id),
);

final class TransactionWrites {
  const new({
    required this._api,
    required this._written,
    required this._usedAccount,
  });

  final TransactionsApi _api;
  final void Function(Set<DataSet> changed) _written;
  final void Function(String accountId) _usedAccount;

  Future<Transaction> create(TransactionDraft draft) async {
    final saved = await _api.create(draft);
    _usedAccount(saved.accountId);
    _written(DataSet.ledger);
    return saved;
  }

  Future<Transaction> update(
    String id,
    TransactionChanges changes, {
    TransactionScope scope = TransactionScope.only,
  }) async {
    final saved = await _api.update(id, changes, scope: scope);
    _written({
      ...changes.touches,
      if (scope != TransactionScope.only) DataSet.recurrences,
    });
    return saved;
  }

  Future<void> delete(
    String id, {
    TransactionScope scope = TransactionScope.only,
  }) async {
    await _api.delete(id, scope: scope);
    _written({
      ...DataSet.ledger,
      if (scope != TransactionScope.only) DataSet.recurrences,
    });
  }
}
