import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/network/api_body.dart';
import 'package:monthra/core/network/api_client.dart';
import 'package:monthra/core/network/api_providers.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';
import 'package:monthra/features/transactions/domain/transactions_query.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'transactions_api.g.dart';

@Riverpod(keepAlive: true)
TransactionsApi transactionsApi(Ref ref) =>
    TransactionsApi(ref.watch(apiClientProvider));

/// The transaction routes of the API (the OpenAPI's `transactions` tag).
/// Every failure is an `ApiException`.
class TransactionsApi {
  const new(this._api);

  final ApiClient _api;

  static const String _root = '/transactions';

  static String _path(String id) => '$_root/${Uri.encodeComponent(id)}';

  static Transaction _transaction(Map<String, Object?>? data) =>
      readJson<Transaction>(data, Transaction.fromJson);

  /// One page (50) of the transactions [query] selects, newest day first,
  /// after [cursor] (the last page's `nextCursor`). [today] is the
  /// reader's day (`asOf`): the recurrences' occurrences due up to it are
  /// created first.
  Future<TransactionPage> list(
    TransactionsQuery query, {
    String? cursor,
    DateTime? today,
  }) async {
    final response = await _api.get<Map<String, Object?>>(
      _root,
      query: {
        ...query.toApi(),
        'cursor': ?cursor,
        if (today != null) 'asOf': civilDate(today),
      },
    );
    return _page(response.data);
  }

  /// Every transaction from [from] through [to] (civil days), newest day
  /// first: page after page of [pageSize] (the API's most, 100) until the
  /// last, since the earliest come last. For a short stretch, as the
  /// dashboard's coming days.
  Future<List<Transaction>> between(
    DateTime from,
    DateTime to, {
    DateTime? today,
  }) async {
    final out = <Transaction>[];
    String? cursor;
    do {
      final response = await _api.get<Map<String, Object?>>(
        _root,
        query: {
          'from': civilDate(from),
          'to': civilDate(to),
          'limit': pageSize,
          'cursor': ?cursor,
          if (today != null) 'asOf': civilDate(today),
        },
      );
      final page = _page(response.data);
      out.addAll(page.items);
      cursor = page.nextCursor;
    } while (cursor != null);
    return out;
  }

  /// The most transactions one page of `GET /transactions` holds.
  static const int pageSize = 100;

  static TransactionPage _page(Map<String, Object?>? data) =>
      readJson<TransactionPage>(
        data,
        (json) => (
          items: [
            for (final t in json['transactions']! as List<Object?>)
              Transaction.fromJson(t! as Map<String, Object?>),
          ],
          nextCursor: json['nextCursor'] as String?,
        ),
      );

  /// Creates [draft]; a purchase in installments answers its first one.
  Future<Transaction> create(TransactionDraft draft) async {
    final response = await _api.post<Map<String, Object?>>(
      _root,
      data: draft.toJson(),
    );
    return _transaction(response.data);
  }

  /// Applies [changes] to transaction [id] and, in a series, as far as
  /// [scope] reaches; answers the one addressed.
  Future<Transaction> update(
    String id,
    TransactionChanges changes, {
    TransactionScope scope = TransactionScope.only,
  }) async {
    final response = await _api.patch<Map<String, Object?>>(
      _path(id),
      data: changes.toJson(),
      query: {if (scope != TransactionScope.only) 'scope': scope.wire},
    );
    return _transaction(response.data);
  }

  /// Deletes transaction [id] and, in a series, as far as [scope] reaches.
  Future<void> delete(
    String id, {
    TransactionScope scope = TransactionScope.only,
  }) => _api.delete<void>(
    _path(id),
    query: {if (scope != TransactionScope.only) 'scope': scope.wire},
  );

  /// The caller's tags, most used first (at most 200).
  Future<List<TagUse>> tags() async {
    final response = await _api.get<Map<String, Object?>>('$_root/tags');
    return readJson<List<TagUse>>(
      response.data,
      (json) => [
        for (final raw in json['tags']! as List<Object?>)
          if (raw case {'tag': final String tag, 'count': final int count})
            (tag: tag, count: count),
      ],
    );
  }
}
