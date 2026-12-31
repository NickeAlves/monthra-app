import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:monthra/core/data/data_revision.dart';
import 'package:monthra/core/dates/clock.dart';
import 'package:monthra/core/network/api_exception.dart';
import 'package:monthra/core/network/api_providers.dart';
import 'package:monthra/features/auth/application/auth_controller.dart';
import 'package:monthra/features/auth/application/auth_state.dart';
import 'package:monthra/features/investments/data/investments_api.dart';
import 'package:monthra/features/investments/data/models/investment.dart';
import 'package:monthra/features/investments/data/models/investment_drafts.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'investments_providers.freezed.dart';
part 'investments_providers.g.dart';

DateTime _today(Ref ref) {
  final now = ref.read(clockProvider)();
  return DateTime(now.year, now.month, now.day);
}

/// The signed-in person's portfolio: the investments page, an
/// investment's page (an id not in it is "not found") and, later, the
/// dashboard read it. Reset when the signed-in person changes, read again
/// after a write that changes it ([dataRevisionProvider]); empty signed out.
@Riverpod(retry: noProviderRetry)
Future<Portfolio> portfolio(Ref ref) {
  final userId = ref.watch(
    authControllerProvider.select((s) => s is SignedIn ? s.me.id : null),
  );
  ref.watch(dataRevisionProvider.select((r) => r[DataSet.investments]));
  if (userId == null) return Future.value(Portfolio.empty);
  return ref.watch(investmentsApiProvider).portfolio();
}

/// The pages of an investment's movements read so far.
@freezed
abstract class MovementsFeedState with _$MovementsFeedState {
  const factory({
    required List<Movement> items,

    /// Where the next page starts; null once the last one is in.
    required String? nextCursor,
    @Default(false) bool loadingMore,
    ApiException? moreError,
  }) = _MovementsFeedState;

  const new _();

  bool get hasMore => nextCursor != null;
}

/// Investment [investmentId]'s movements (only [type]'s when given),
/// newest first, a page at a time: the first on build, the next through
/// [loadMore]. Read again from the first page after a write to the
/// investments.
@Riverpod(retry: noProviderRetry)
class MovementsFeed extends _$MovementsFeed {
  @override
  Future<MovementsFeedState> build(
    String investmentId,
    MovementType? type,
  ) async {
    final userId = ref.watch(
      authControllerProvider.select((s) => s is SignedIn ? s.me.id : null),
    );
    ref.watch(dataRevisionProvider.select((r) => r[DataSet.investments]));
    if (userId == null) {
      return const MovementsFeedState(items: [], nextCursor: null);
    }
    final page = await ref
        .watch(investmentsApiProvider)
        .movements(investmentId, type: type);
    return MovementsFeedState(items: page.items, nextCursor: page.nextCursor);
  }

  /// Reads the next page, unless one is on its way, the last one is in or
  /// the first one is still loading. A failure stays in
  /// [MovementsFeedState.moreError]; the pages read so far stay.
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
          .read(investmentsApiProvider)
          .movements(investmentId, type: type, cursor: cursor);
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

/// The investment writes of the screens. Each one tells the readers
/// ([dataRevisionProvider]) what it changed once the server answered: the
/// portfolio and its movements, and the dashboard when a payout is
/// involved.
@Riverpod(keepAlive: true)
InvestmentWrites investmentWrites(Ref ref) => InvestmentWrites(
  api: ref.watch(investmentsApiProvider),
  written: (changed) => ref.read(dataRevisionProvider.notifier).bump(changed),
  today: () => _today(ref),
);

final class InvestmentWrites {
  const new({required this._api, required this._written, required this._today});

  final InvestmentsApi _api;
  final void Function(Set<DataSet> changed) _written;
  final DateTime Function() _today;

  Future<Investment> create(InvestmentDraft draft) async {
    final saved = await _api.create(draft);
    _written(const {DataSet.investments});
    return saved;
  }

  Future<Investment> update(String id, InvestmentChanges changes) async {
    final saved = await _api.update(id, changes);
    _written(const {DataSet.investments});
    return saved;
  }

  Future<void> delete(String id) async {
    await _api.delete(id);
    _written(const {DataSet.investments, DataSet.summary});
  }

  Future<Movement> createMovement(String id, MovementDraft draft) async {
    final saved = await _api.createMovement(id, draft, today: _today());
    _written(_movementTouches(saved));
    return saved;
  }

  Future<Movement> updateMovement(
    String id,
    String movementId,
    MovementChanges changes,
  ) async {
    final saved = await _api.updateMovement(
      id,
      movementId,
      changes,
      today: _today(),
    );
    _written(_movementTouches(saved));
    return saved;
  }

  Future<void> deleteMovement(String id, Movement movement) async {
    await _api.deleteMovement(id, movement.id);
    _written(_movementTouches(movement));
  }

  /// Reads again after a refusal that says the lists are stale.
  void refresh() => _written(const {DataSet.investments, DataSet.summary});

  /// A payout is income of its month on the dashboard; the other
  /// movements stay in the portfolio.
  static Set<DataSet> _movementTouches(Movement movement) => {
    DataSet.investments,
    if (movement.type == MovementType.income) DataSet.summary,
  };
}
