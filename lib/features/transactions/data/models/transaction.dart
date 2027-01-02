import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:monthra/core/data/data_revision.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/forms/tags_field.dart';
import 'package:monthra/core/json/converters.dart';
import 'package:monthra/core/money/currency.dart';

part 'transaction.freezed.dart';
part 'transaction.g.dart';

/// Which way a transaction moves money (server `domain.TransactionKind`);
/// it never changes.
enum TransactionKind {
  /// Money out of `accountId`.
  expense,

  /// Money into `accountId`.
  income,

  /// Money from `accountId` to `toAccountId`, both the owner's.
  transfer,

  /// A kind this build does not know yet.
  unknown,
}

/// Where a transaction comes from.
@JsonEnum(fieldRename: FieldRename.snake)
enum TransactionSource {
  manual,

  /// Imported from a bank: its amount and date are the bank's (§7.7).
  openFinance,

  /// A source this build does not know yet.
  unknown,
}

/// One installment of a purchase paid in [count] parts.
@freezed
abstract class Installment with _$Installment {
  const factory({
    required String groupId,
    required int number,
    required int count,
  }) = _Installment;

  factory fromJson(Map<String, Object?> json) => _$InstallmentFromJson(json);
}

/// The recurrence an occurrence came from, and the day its rule gave it
/// (which a change of date leaves as it was).
@freezed
abstract class RecurrenceLink with _$RecurrenceLink {
  const factory({
    required String id,
    @CivilDateConverter() required DateTime occurrenceDate,
  }) = _RecurrenceLink;

  factory fromJson(Map<String, Object?> json) => _$RecurrenceLinkFromJson(json);
}

/// An expense, income or transfer of the caller (`Transaction` in the
/// OpenAPI). [amount] is always positive, in minor units of [currency]
/// (the account's); [kind] gives the direction. A transfer also carries
/// what arrived ([toAmount] in [toCurrency]).
@freezed
abstract class Transaction with _$Transaction {
  const factory({
    required String id,
    @JsonKey(unknownEnumValue: TransactionKind.unknown)
    required TransactionKind kind,
    required String accountId,
    @CurrencyConverter() required Currency currency,

    /// Null on a transfer.
    required String? categoryId,
    required String? toAccountId,
    @CurrencyConverter() required Currency? toCurrency,
    required int amount,
    required int? toAmount,

    /// A civil day (local midnight).
    @CivilDateConverter() required DateTime date,

    /// The invoice of the account leg when it is a credit card.
    @YearMonthConverter() required YearMonth? invoiceMonth,

    /// The invoice a transfer to a card pays.
    @YearMonthConverter() required YearMonth? toInvoiceMonth,
    required String description,
    required List<String> tags,
    required Installment? installment,
    required RecurrenceLink? recurrence,
    @JsonKey(unknownEnumValue: TransactionSource.unknown)
    required TransactionSource source,
  }) = _Transaction;

  const new _();

  factory fromJson(Map<String, Object?> json) => _$TransactionFromJson(json);

  bool get isTransfer => kind == TransactionKind.transfer;

  /// Part of a series (an installment or an occurrence): a change may
  /// reach the others.
  bool get inSeries => installment != null || recurrence != null;

  /// Imported from a bank: its amount and date stay the bank's.
  bool get imported => source == TransactionSource.openFinance;

  /// What this moves on account [id], in [currencyFor] it (the server's
  /// balance rule): income adds [amount] to its account, an expense or a
  /// transfer takes it away, and a transfer adds [toAmount] to its
  /// destination. Zero for an account it does not touch.
  int signedFor(String id) {
    if (accountId == id) {
      return switch (kind) {
        TransactionKind.income => amount,
        TransactionKind.expense || TransactionKind.transfer => -amount,
        // A kind this build does not know moves nothing it can tell.
        TransactionKind.unknown => 0,
      };
    }
    if (isTransfer && toAccountId == id) return toAmount ?? amount;
    return 0;
  }

  /// The currency of the leg on account [id]: [toCurrency] on a
  /// transfer's destination, else [currency].
  Currency currencyFor(String id) =>
      isTransfer && toAccountId == id && accountId != id
      ? toCurrency ?? currency
      : currency;

  // The description and tags may be personal data: never in a log (§6.6).
  @override
  String toString() => 'Transaction(id: $id, kind: ${kind.name})';
}

/// One page of `GET /transactions`, and the cursor of the next one (null
/// on the last page).
typedef TransactionPage = ({List<Transaction> items, String? nextCursor});

/// One of the caller's tags and how many transactions carry it
/// (`GET /transactions/tags`).
typedef TagUse = ({String tag, int count});

/// Bounds of the transaction fields (server `internal/domain/transaction.go`).
abstract final class TransactionLimits {
  static const maxDescription = 200;
  static const int maxTags = TagLimits.max;
  static const int maxTag = TagLimits.maxLength;
  static const maxSearch = 100;
  static const minInstallments = 2;
  static const maxInstallments = 48;

  /// How far from its default invoice a card leg may go, in months.
  static const maxInvoiceShift = 12;
}

/// How far a change to a transaction in a series reaches.
enum TransactionScope {
  /// That transaction alone.
  only('this'),

  /// It and the ones after it.
  future('future'),

  /// The whole series.
  all('all');

  new(this.wire);

  final String wire;
}

/// A new transaction (`TransactionCreate` in the OpenAPI). [amount] is the
/// total of a purchase in [installments] (2 to 48, expenses only).
@immutable
final class TransactionDraft {
  const new({
    required this.kind,
    required this.accountId,
    required this.amount,
    required this.date,
    this.categoryId,
    this.toAccountId,
    this.toAmount,
    this.invoiceMonth,
    this.toInvoiceMonth,
    this.description = '',
    this.tags = const [],
    this.installments,
  });

  final TransactionKind kind;
  final String accountId;
  final int amount;
  final DateTime date;
  final String? categoryId;
  final String? toAccountId;
  final int? toAmount;

  /// Sent only when the person picked an invoice: the server picks the
  /// default by the day otherwise.
  final YearMonth? invoiceMonth;
  final YearMonth? toInvoiceMonth;
  final String description;
  final List<String> tags;
  final int? installments;

  Map<String, Object?> toJson() {
    final transfer = kind == TransactionKind.transfer;
    return {
      'kind': kind.name,
      'accountId': accountId,
      'amount': amount,
      'date': civilDate(date),
      if (!transfer) 'categoryId': ?categoryId,
      if (transfer) 'toAccountId': ?toAccountId,
      if (transfer) 'toAmount': ?toAmount,
      if (invoiceMonth case final month?) 'invoiceMonth': month.toString(),
      if (transfer)
        if (toInvoiceMonth case final month?)
          'toInvoiceMonth': month.toString(),
      if (description.isNotEmpty) 'description': description,
      if (tags.isNotEmpty) 'tags': tags,
      if (kind == TransactionKind.expense)
        if (installments case final n? when n >= 2) 'installments': n,
    };
  }

  @override
  String toString() => 'TransactionDraft(kind: ${kind.name})';
}

/// A change to a transaction (`TransactionPatch` in the OpenAPI): only
/// what is set goes out.
@immutable
final class TransactionChanges {
  const new({
    this.accountId,
    this.categoryId,
    this.toAccountId,
    this.amount,
    this.toAmount,
    this.date,
    this.invoiceMonth,
    this.toInvoiceMonth,
    this.description,
    this.tags,
  });

  /// What the form ([after], as a draft of the same kind) changes on
  /// [before]. An invoice goes out only when the person picked one that
  /// differs: the server picks it again when the day or the account
  /// moves, and an empty one would undo a choice made earlier.
  factory between({
    required Transaction before,
    required TransactionDraft after,
  }) {
    final transfer = before.isTransfer;
    final tagsChanged = !_sameList(after.tags, before.tags);
    return TransactionChanges(
      accountId: after.accountId == before.accountId ? null : after.accountId,
      categoryId: transfer || after.categoryId == before.categoryId
          ? null
          : after.categoryId,
      toAccountId: !transfer || after.toAccountId == before.toAccountId
          ? null
          : after.toAccountId,
      amount: after.amount == before.amount ? null : after.amount,
      toAmount:
          !transfer ||
              after.toAmount == null ||
              after.toAmount == before.toAmount
          ? null
          : after.toAmount,
      date: _sameDay(after.date, before.date) ? null : after.date,
      invoiceMonth:
          after.invoiceMonth == null ||
              after.invoiceMonth == before.invoiceMonth
          ? null
          : after.invoiceMonth,
      toInvoiceMonth:
          !transfer ||
              after.toInvoiceMonth == null ||
              after.toInvoiceMonth == before.toInvoiceMonth
          ? null
          : after.toInvoiceMonth,
      description: after.description == before.description
          ? null
          : after.description,
      tags: tagsChanged ? after.tags : null,
    );
  }

  final String? accountId;
  final String? categoryId;
  final String? toAccountId;
  final int? amount;
  final int? toAmount;
  final DateTime? date;
  final YearMonth? invoiceMonth;
  final YearMonth? toInvoiceMonth;
  final String? description;
  final List<String>? tags;

  bool get isEmpty => toJson().isEmpty;

  /// What it changes on the server besides the series' recurrence: a text
  /// or its tags only the lists, another category the sums by category
  /// too, anything else the whole ledger.
  Set<DataSet> get touches {
    final fields = toJson().keys.toSet()..removeAll({'description', 'tags'});
    if (fields.isEmpty) return const {DataSet.transactions};
    if (fields.length == 1 && fields.contains('categoryId')) {
      return const {DataSet.transactions, DataSet.summary, DataSet.budgets};
    }
    return DataSet.ledger;
  }

  Map<String, Object?> toJson() => {
    'accountId': ?accountId,
    'categoryId': ?categoryId,
    'toAccountId': ?toAccountId,
    'amount': ?amount,
    'toAmount': ?toAmount,
    if (date case final day?) 'date': civilDate(day),
    if (invoiceMonth case final month?) 'invoiceMonth': month.toString(),
    if (toInvoiceMonth case final month?) 'toInvoiceMonth': month.toString(),
    'description': ?description,
    'tags': ?tags,
  };

  @override
  String toString() => 'TransactionChanges(${toJson().keys.join(', ')})';
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

bool _sameList(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
