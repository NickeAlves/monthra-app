import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/network/api_body.dart';
import 'package:monthra/core/network/api_client.dart';
import 'package:monthra/core/network/api_providers.dart';
import 'package:monthra/features/budgets/data/models/budget.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'budgets_api.g.dart';

@Riverpod(keepAlive: true)
BudgetsApi budgetsApi(Ref ref) => BudgetsApi(ref.watch(apiClientProvider));

/// The budget routes of the API (the OpenAPI's `budgets` tag). Every call
/// but `delete` sends `today` (the reader's civil day) as `asOf`: the
/// server first records the recurrences due and copies the budgets into
/// the reader's month, which also decides which months take writes. Every
/// failure is an `ApiException`.
class BudgetsApi {
  const new(this._api);

  final ApiClient _api;

  static const String _root = '/budgets';

  static String _path(String id) => '$_root/${Uri.encodeComponent(id)}';

  static Budget _budget(Map<String, Object?>? data) =>
      readJson<Budget>(data, Budget.fromJson);

  static Map<String, Object?> _asOf(DateTime? today) => {
    if (today != null) 'asOf': civilDate(today),
  };

  /// [month]'s budgets with what the month's expenses took of them; a
  /// month after the reader's is a projection of the current one.
  Future<BudgetMonth> month(YearMonth month, {DateTime? today}) async {
    final response = await _api.get<Map<String, Object?>>(
      _root,
      query: {'month': month.toString(), ..._asOf(today)},
    );
    return readJson<BudgetMonth>(response.data, BudgetMonth.fromJson);
  }

  /// Creates [draft]; `409 budget_exists` when its category already has
  /// one that month.
  Future<Budget> create(BudgetDraft draft, {DateTime? today}) async {
    final response = await _api.post<Map<String, Object?>>(
      _root,
      data: draft.toJson(),
      query: _asOf(today),
    );
    return _budget(response.data);
  }

  /// Applies [changes] to budget [id]: in the reader's month they carry
  /// on to the next months, in an earlier one they stay there.
  Future<Budget> update(
    String id,
    BudgetChanges changes, {
    DateTime? today,
  }) async {
    final response = await _api.patch<Map<String, Object?>>(
      _path(id),
      data: changes.toJson(),
      query: _asOf(today),
    );
    return _budget(response.data);
  }

  /// Deletes budget [id] from its month (and, in the reader's month, from
  /// the months after it); the expenses stay.
  Future<void> delete(String id) => _api.delete<void>(_path(id));
}
