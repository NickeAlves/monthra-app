import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:monthra/core/data/data_revision.dart';
import 'package:monthra/core/dates/clock.dart';
import 'package:monthra/core/network/api_providers.dart';
import 'package:monthra/features/auth/application/auth_controller.dart';
import 'package:monthra/features/auth/application/auth_state.dart';
import 'package:monthra/features/recurrences/data/models/recurrence.dart';
import 'package:monthra/features/recurrences/data/recurrences_api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'recurrences_providers.g.dart';

DateTime _today(Ref ref) {
  final now = ref.read(clockProvider)();
  return DateTime(now.year, now.month, now.day);
}

/// Every recurrence of the signed-in person (at most 200), ended ones
/// included: the page and the detail read it (an id not in it is gone).
/// Reset when the signed-in person changes, read again after a write
/// ([dataRevisionProvider]); empty signed out.
@Riverpod(retry: noProviderRetry)
Future<List<Recurrence>> recurrences(Ref ref) {
  final userId = ref.watch(
    authControllerProvider.select((s) => s is SignedIn ? s.me.id : null),
  );
  ref.watch(dataRevisionProvider.select((r) => r[DataSet.recurrences]));
  if (userId == null) return Future.value(const []);
  return ref.watch(recurrencesApiProvider).list(today: _today(ref));
}

/// The occurrences the signed-in person's recurrences will create in the
/// next [days] days (after today), the earliest first. Reset with the
/// signed-in person, read again after a write; empty signed out.
@Riverpod(retry: noProviderRetry)
Future<List<UpcomingOccurrence>> upcomingOccurrences(Ref ref, int days) {
  final userId = ref.watch(
    authControllerProvider.select((s) => s is SignedIn ? s.me.id : null),
  );
  ref.watch(dataRevisionProvider.select((r) => r[DataSet.recurrences]));
  if (userId == null) return Future.value(const []);
  final today = _today(ref);
  return ref
      .watch(recurrencesApiProvider)
      .upcoming(
        to: DateTime(today.year, today.month, today.day + days),
        today: today,
      );
}

/// The occurrences the signed-in person's recurrences will create from
/// [from] through [to] (civil days; only those after today exist), the
/// earliest first: one request per stretch, which the lists then filter.
/// Reset with the signed-in person, read again after a write; empty
/// signed out.
@Riverpod(retry: noProviderRetry)
Future<List<UpcomingOccurrence>> upcomingBetween(
  Ref ref,
  DateTime from,
  DateTime to,
) {
  final userId = ref.watch(
    authControllerProvider.select((s) => s is SignedIn ? s.me.id : null),
  );
  ref.watch(dataRevisionProvider.select((r) => r[DataSet.recurrences]));
  if (userId == null) return Future.value(const []);
  return ref
      .watch(recurrencesApiProvider)
      .upcoming(from: from, to: to, today: _today(ref));
}

/// The recurrence writes of the screens. Each one tells the readers
/// ([dataRevisionProvider]) what it changed once the server answered: a
/// write may record occurrences, which move the whole ledger.
@Riverpod(keepAlive: true)
RecurrenceWrites recurrenceWrites(Ref ref) => RecurrenceWrites(
  api: ref.watch(recurrencesApiProvider),
  written: (changed) => ref.read(dataRevisionProvider.notifier).bump(changed),
  today: () => _today(ref),
);

final class RecurrenceWrites {
  const new({required this._api, required this._written, required this._today});

  final RecurrencesApi _api;
  final void Function(Set<DataSet> changed) _written;
  final DateTime Function() _today;

  Future<Recurrence> create(RecurrenceDraft draft) async {
    final saved = await _api.create(draft, today: _today());
    _written(const {...DataSet.ledger, DataSet.recurrences});
    return saved;
  }

  Future<Recurrence> update(String id, RecurrenceChanges changes) async {
    final saved = await _api.update(id, changes, today: _today());
    _written(changes.touches);
    return saved;
  }

  /// Ends recurrence [id] today: nothing new from tomorrow on, and it
  /// stays listed as ended.
  Future<Recurrence> stop(String id) =>
      update(id, RecurrenceChanges(endDate: _today()));

  Future<void> delete(String id) async {
    await _api.delete(id);
    // What it recorded stays; what was still to come leaves the sums.
    _written(const {DataSet.recurrences, DataSet.summary, DataSet.budgets});
  }
}
