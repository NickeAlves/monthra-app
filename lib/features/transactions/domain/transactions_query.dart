import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:monthra/app/routes.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/format/fold_text.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';

part 'transactions_query.freezed.dart';

/// What the transactions page shows: one [month] and the filters on it,
/// or a card's [invoice] in place of the month. It lives in the address
/// (`/transactions?month&account&invoice&category&kind&tag&q`), so history
/// and links keep it.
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

    /// A card's invoice: its entries (charges, credits and payments to
    /// it) in place of [month]'s days. Only with [accountId], as the API
    /// asks.
    YearMonth? invoice,

    /// One recurrence's occurrences, every day (a recurrence's page): not
    /// part of the address.
    String? recurrenceId,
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
    final accountId = text('account', 64);
    return TransactionsQuery(
      month: month ?? current,
      accountId: accountId,
      invoice: accountId == null ? null : YearMonth.tryParse(params['invoice']),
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

  /// How many filters are on (the month is not one; the invoice is).
  int get filterCount => [
    accountId,
    categoryId,
    kind,
    tag,
    search,
    invoice,
  ].where((v) => v != null).length;

  bool get hasFilters => filterCount > 0;

  /// The month without filters: the invoice's month when one was on.
  TransactionsQuery get cleared => TransactionsQuery(month: invoice ?? month);

  /// The page's address for this query: no `month` for [current], nor
  /// while an invoice is on.
  String location(YearMonth current) {
    final params = {
      if (invoice == null && month != current) 'month': month.toString(),
      'account': ?accountId,
      if (invoice case final invoice?) 'invoice': invoice.toString(),
      'category': ?categoryId,
      if (kind case final kind?) 'kind': kind.name,
      'tag': ?tag,
      'q': ?search,
    };
    return params.isEmpty
        ? AppRoutes.transactions
        : Uri(path: AppRoutes.transactions, queryParameters: params).toString();
  }

  /// The query of `GET /transactions`: the month's days (or the invoice,
  /// or a recurrence's occurrences on any day) and the filters.
  Map<String, Object?> toApi() => {
    if (recurrenceId case final id?)
      'recurrenceId': id
    else if (invoice case final invoice?)
      'invoice': invoice.toString()
    else ...{
      'from': civilDate(month.firstDay),
      'to': civilDate(month.day(month.length)),
    },
    'accountId': ?accountId,
    'categoryId': ?categoryId,
    if (kind case final kind?) 'kind': kind.name,
    'tag': ?tag,
    'q': ?search,
  };

  /// Whether [t] is one `GET /transactions` would list for this query's
  /// filters (the days aside: [scheduledWindow] bounds them), as the server
  /// filters: the account on either leg, the category, the kind, the tag,
  /// the search within the folded description ([foldText]), a card's
  /// invoice on the account's leg or on the leg that pays it, and the
  /// recurrence. For the occurrences the recurrences will still record,
  /// which the API never lists.
  bool matches(Transaction t) {
    if (accountId case final id?
        when t.accountId != id && t.toAccountId != id) {
      return false;
    }
    if (invoice case final invoice?) {
      final onAccount = t.accountId == accountId && t.invoiceMonth == invoice;
      final paying = t.toAccountId == accountId && t.toInvoiceMonth == invoice;
      if (!onAccount && !paying) return false;
    }
    if (categoryId case final id? when t.categoryId != id) return false;
    if (kind case final kind? when t.kind != kind) return false;
    if (tag case final tag? when !t.tags.contains(tag)) return false;
    if (search case final search?
        when !foldText(t.description).contains(foldText(search))) {
      return false;
    }
    if (recurrenceId case final id? when t.recurrence?.id != id) return false;
    return true;
  }

  /// The days whose projected occurrences this query shows: after [today]
  /// (what is due up to it is already recorded) and at most [horizonDays]
  /// past it (as far as `GET /recurrences/upcoming` reaches), within the
  /// month; for a card's invoice, from two months before it to the month
  /// after it, which holds its purchases whatever the card's closing day,
  /// and the payments of it ([matches] keeps only its own). Null when no
  /// day is left, and for a recurrence's own list (its next ones show on
  /// its page).
  ({DateTime from, DateTime to})? scheduledWindow(
    DateTime today, {
    required int horizonDays,
  }) {
    if (recurrenceId != null) return null;
    final first = switch (invoice) {
      final invoice? => invoice.addMonths(-2).firstDay,
      null => month.firstDay,
    };
    final last = switch (invoice) {
      final invoice? => invoice.addMonths(1).day(31),
      null => month.day(month.length),
    };
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final limit = DateTime(today.year, today.month, today.day + horizonDays);
    final from = first.isAfter(tomorrow) ? first : tomorrow;
    final to = last.isBefore(limit) ? last : limit;
    return to.isBefore(from) ? null : (from: from, to: to);
  }
}
