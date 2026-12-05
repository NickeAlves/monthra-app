import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:monthra/app/routes.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';

part 'transactions_query.freezed.dart';

/// What the transactions page shows: one [month] and the filters on it.
/// It lives in the address (`/transactions?month&account&category&kind&tag&q`),
/// so history and links keep it.
@freezed
abstract class TransactionsQuery with _$TransactionsQuery {
  const factory({
    required YearMonth month,
    String? accountId,
    String? categoryId,
    TransactionKind? kind,

    /// Lower case, as tags are stored.
    String? tag,

    /// Text in the description.
    String? search,
  }) = _TransactionsQuery;

  const new _();

  /// What [uri] asks for; [current] when it names no month, or one the
  /// API does not take. A value the API would refuse is dropped.
  factory fromUri(Uri uri, YearMonth current) {
    final params = uri.queryParameters;
    String? text(String key, int max) {
      final value = params[key]?.trim();
      return value == null || value.isEmpty || value.length > max
          ? null
          : value;
    }

    final month = YearMonth.tryParse(params['month']);
    final kind = params['kind'];
    return TransactionsQuery(
      month: month ?? current,
      accountId: text('account', 64),
      categoryId: text('category', 64),
      kind: kinds.where((k) => k.name == kind).firstOrNull,
      tag: text('tag', TransactionLimits.maxTag)?.toLowerCase(),
      search: text('q', TransactionLimits.maxSearch),
    );
  }

  /// The kinds a filter takes.
  static const List<TransactionKind> kinds = [
    TransactionKind.expense,
    TransactionKind.income,
    TransactionKind.transfer,
  ];

  /// How many filters are on (the month is not one).
  int get filterCount =>
      [accountId, categoryId, kind, tag, search].where((v) => v != null).length;

  bool get hasFilters => filterCount > 0;

  /// The same month without filters.
  TransactionsQuery get cleared => TransactionsQuery(month: month);

  /// The page's address for this query: no `month` for [current].
  String location(YearMonth current) {
    final params = {
      if (month != current) 'month': month.toString(),
      'account': ?accountId,
      'category': ?categoryId,
      if (kind case final kind?) 'kind': kind.name,
      'tag': ?tag,
      'q': ?search,
    };
    return params.isEmpty
        ? AppRoutes.transactions
        : Uri(path: AppRoutes.transactions, queryParameters: params).toString();
  }

  /// The query of `GET /transactions`: the month's days and the filters.
  Map<String, Object?> toApi() => {
    'from': civilDate(month.firstDay),
    'to': civilDate(month.day(month.length)),
    'accountId': ?accountId,
    'categoryId': ?categoryId,
    if (kind case final kind?) 'kind': kind.name,
    'tag': ?tag,
    'q': ?search,
  };
}
