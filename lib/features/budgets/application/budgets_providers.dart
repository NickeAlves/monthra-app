import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:monthra/core/data/data_revision.dart';
import 'package:monthra/core/dates/clock.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/network/api_providers.dart';
import 'package:monthra/features/auth/application/auth_controller.dart';
import 'package:monthra/features/auth/application/auth_state.dart';
import 'package:monthra/features/budgets/data/budgets_api.dart';
import 'package:monthra/features/budgets/data/models/budget.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'budgets_providers.g.dart';

DateTime _today(Ref ref) {
  final now = ref.read(clockProvider)();
  return DateTime(now.year, now.month, now.day);
}

/// [month]'s budgets of the signed-in person, with what the month's
/// expenses took of them: the budgets page and the dashboard read it.
/// Reset when the signed-in person changes, read again after a write that
/// moves them ([dataRevisionProvider]: an expense moves what was spent, a
/// deleted category takes its budgets along); empty signed out.
@Riverpod(retry: noProviderRetry)
Future<BudgetMonth> budgetMonth(Ref ref, YearMonth month) {
  final userId = ref.watch(
    authControllerProvider.select((s) => s is SignedIn ? s.me.id : null),
  );
  ref.watch(dataRevisionProvider.select((r) => r[DataSet.budgets]));
  if (userId == null) return Future.value(BudgetMonth.empty(month));
  return ref.watch(budgetsApiProvider).month(month, today: _today(ref));
}

/// The budget writes of the screens. Each one tells the readers
/// ([dataRevisionProvider]) once the server answered. Only the budgets
/// change: no other figure depends on them.
@Riverpod(keepAlive: true)
BudgetWrites budgetWrites(Ref ref) => BudgetWrites(
  api: ref.watch(budgetsApiProvider),
  written: (changed) => ref.read(dataRevisionProvider.notifier).bump(changed),
  today: () => _today(ref),
);

final class BudgetWrites {
  const new({required this._api, required this._written, required this._today});

  final BudgetsApi _api;
  final void Function(Set<DataSet> changed) _written;
  final DateTime Function() _today;

  Future<Budget> create(BudgetDraft draft) async {
    final saved = await _api.create(draft, today: _today());
    _written(const {DataSet.budgets});
    return saved;
  }

  Future<Budget> update(String id, BudgetChanges changes) async {
    final saved = await _api.update(id, changes, today: _today());
    _written(const {DataSet.budgets});
    return saved;
  }

  Future<void> delete(String id) async {
    await _api.delete(id);
    _written(const {DataSet.budgets});
  }

  /// Reads again after a refusal that says the list is stale (a budget
  /// created or deleted elsewhere).
  void refresh() => _written(const {DataSet.budgets, DataSet.categories});
}
