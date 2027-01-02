import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:monthra/core/data/data_revision.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/json/converters.dart';
import 'package:monthra/core/money/currency.dart';
import 'package:monthra/features/recurrences/domain/recurrence_rule.dart';
import 'package:monthra/features/transactions/data/models/transaction.dart';

part 'recurrence.freezed.dart';
part 'recurrence.g.dart';

/// How often a recurrence repeats (server `domain.Frequency`), every
/// `interval` of them.
enum RecurrenceFrequency {
  daily,
  weekly,
  monthly,
  yearly,

  /// A frequency this build does not know yet.
  unknown,
}

/// A transaction that repeats (`Recurrence` in the OpenAPI): the fields of
/// a transaction without its day, and a rule counted from [startDate].
/// Its occurrences are created as transactions when they fall due, each
/// with a `recurrence` link back to it.
@freezed
abstract class Recurrence with _$Recurrence {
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
    required String description,
    required List<String> tags,
    @JsonKey(unknownEnumValue: RecurrenceFrequency.unknown)
    required RecurrenceFrequency frequency,
    required int interval,
    @CivilDateConverter() required DateTime startDate,

    /// The last day an occurrence may fall on; null for no end.
    @CivilDateConverter() required DateTime? endDate,

    /// The next occurrence not created yet; null once it ended.
    @CivilDateConverter() required DateTime? nextDate,

    /// The last occurrence created; null before the first.
    @CivilDateConverter() required DateTime? lastDate,
    @JsonKey(unknownEnumValue: TransactionSource.unknown)
    required TransactionSource source,
  }) = _Recurrence;

  const new _();

  factory fromJson(Map<String, Object?> json) => _$RecurrenceFromJson(json);

  /// It still has occurrences to create.
  bool get active => nextDate != null;

  bool get isTransfer => kind == TransactionKind.transfer;

  RecurrenceRule get rule => RecurrenceRule(
    frequency: frequency,
    interval: interval,
    start: startDate,
    end: endDate,
  );

  // The description and tags may be personal data: never in a log (§6.6).
  @override
  String toString() => 'Recurrence(id: $id, kind: ${kind.name})';
}

/// An occurrence a recurrence will create on [date] (`UpcomingOccurrence`
/// in the OpenAPI): a projection, stored nowhere, so it has no id. The
/// invoices follow the cards' current settings.
@freezed
abstract class UpcomingOccurrence with _$UpcomingOccurrence {
  const factory({
    required String recurrenceId,
    @CivilDateConverter() required DateTime date,
    @JsonKey(unknownEnumValue: TransactionKind.unknown)
    required TransactionKind kind,
    required String accountId,
    @CurrencyConverter() required Currency currency,
    required String? categoryId,
    required String? toAccountId,
    @CurrencyConverter() required Currency? toCurrency,
    required int amount,
    required int? toAmount,
    required String description,
    required List<String> tags,
    @YearMonthConverter() required YearMonth? invoiceMonth,
    @YearMonthConverter() required YearMonth? toInvoiceMonth,
  }) = _UpcomingOccurrence;

  const new _();

  factory fromJson(Map<String, Object?> json) =>
      _$UpcomingOccurrenceFromJson(json);

  bool get isTransfer => kind == TransactionKind.transfer;

  /// This occurrence as the transaction its recurrence will record, so the
  /// lists, filters and balances read it like any other (shown as
  /// projected). Its id, `upcoming:{recurrence}:{day}`, names no stored
  /// transaction.
  Transaction asTransaction() => Transaction(
    id: 'upcoming:$recurrenceId:${civilDate(date)}',
    kind: kind,
    accountId: accountId,
    currency: currency,
    categoryId: categoryId,
    toAccountId: toAccountId,
    toCurrency: toCurrency,
    amount: amount,
    toAmount: toAmount,
    date: date,
    invoiceMonth: invoiceMonth,
    toInvoiceMonth: toInvoiceMonth,
    description: description,
    tags: tags,
    installment: null,
    recurrence: RecurrenceLink(id: recurrenceId, occurrenceDate: date),
    source: TransactionSource.manual,
  );

  @override
  String toString() =>
      'UpcomingOccurrence(recurrenceId: $recurrenceId, kind: ${kind.name})';
}

/// Bounds of the recurrence fields (server `internal/domain/recurrence.go`
/// and the recurrences use case).
abstract final class RecurrenceLimits {
  static const maxRecurrences = 200;
  static const minInterval = 1;
  static const maxInterval = 99;
  static const minCount = 1;
  static const maxCount = 1000;

  /// How far past today `GET /recurrences/upcoming` reaches.
  static const maxUpcomingDays = 366;
}

/// A new recurrence (`RecurrenceCreate` in the OpenAPI). It ends on
/// [endDate], after [count] occurrences, or never (both null); never both.
@immutable
final class RecurrenceDraft {
  const new({
    required this.kind,
    required this.accountId,
    required this.amount,
    required this.startDate,
    required this.frequency,
    this.interval = 1,
    this.categoryId,
    this.toAccountId,
    this.toAmount,
    this.description = '',
    this.tags = const [],
    this.endDate,
    this.count,
  }) : assert(endDate == null || count == null, 'an end date or a count');

  final TransactionKind kind;
  final String accountId;
  final int amount;
  final DateTime startDate;
  final RecurrenceFrequency frequency;
  final int interval;
  final String? categoryId;
  final String? toAccountId;
  final int? toAmount;
  final String description;
  final List<String> tags;
  final DateTime? endDate;
  final int? count;

  Map<String, Object?> toJson() {
    final transfer = kind == TransactionKind.transfer;
    return {
      'kind': kind.name,
      'accountId': accountId,
      'amount': amount,
      if (!transfer) 'categoryId': ?categoryId,
      if (transfer) 'toAccountId': ?toAccountId,
      if (transfer) 'toAmount': ?toAmount,
      if (description.isNotEmpty) 'description': description,
      if (tags.isNotEmpty) 'tags': tags,
      'frequency': frequency.name,
      'interval': interval,
      'startDate': civilDate(startDate),
      if (endDate case final day?) 'endDate': civilDate(day),
      'count': ?count,
    };
  }

  @override
  String toString() => 'RecurrenceDraft(kind: ${kind.name})';
}

/// A change to a recurrence (`RecurrencePatch` in the OpenAPI): only what
/// is set goes out. It reaches the next occurrences only, never the ones
/// already created.
@immutable
final class RecurrenceChanges {
  const new({
    this.accountId,
    this.categoryId,
    this.toAccountId,
    this.amount,
    this.toAmount,
    this.description,
    this.tags,
    this.frequency,
    this.interval,
    this.startDate,
    this.endDate,
    this.removeEnd = false,
  });

  /// What the form ([after], a draft of the same kind, with no count)
  /// changes on [before]. [startDate] is the day the person picked for the
  /// next occurrence, sent as the new start (the series starts again
  /// there); the draft's own start is ignored. An end [after] drops goes
  /// out as an empty `endDate`.
  factory between({
    required Recurrence before,
    required RecurrenceDraft after,
    DateTime? startDate,
  }) {
    final transfer = before.isTransfer;
    final end = after.endDate;
    final previousEnd = before.endDate;
    return RecurrenceChanges(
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
      description: after.description == before.description
          ? null
          : after.description,
      tags: _sameList(after.tags, before.tags) ? null : after.tags,
      frequency: after.frequency == before.frequency ? null : after.frequency,
      interval: after.interval == before.interval ? null : after.interval,
      startDate: startDate == null || _sameDay(startDate, before.startDate)
          ? null
          : startDate,
      endDate:
          end == null || (previousEnd != null && _sameDay(end, previousEnd))
          ? null
          : end,
      removeEnd: end == null && previousEnd != null,
    );
  }

  final String? accountId;
  final String? categoryId;
  final String? toAccountId;
  final int? amount;
  final int? toAmount;
  final String? description;
  final List<String>? tags;
  final RecurrenceFrequency? frequency;
  final int? interval;
  final DateTime? startDate;
  final DateTime? endDate;

  /// Sends an empty `endDate`: the recurrence no longer ends.
  final bool removeEnd;

  bool get isEmpty => toJson().isEmpty;

  /// What it changes on the server: a text or its tags only the
  /// occurrences to come, anything else the whole ledger (the new rule may
  /// record occurrences at once).
  Set<DataSet> get touches => {
    DataSet.recurrences,
    if (toJson().keys.any((f) => f != 'description' && f != 'tags'))
      ...DataSet.ledger,
  };

  Map<String, Object?> toJson() => {
    'accountId': ?accountId,
    'categoryId': ?categoryId,
    'toAccountId': ?toAccountId,
    'amount': ?amount,
    'toAmount': ?toAmount,
    'description': ?description,
    'tags': ?tags,
    if (frequency case final f?) 'frequency': f.name,
    'interval': ?interval,
    if (startDate case final day?) 'startDate': civilDate(day),
    if (removeEnd)
      'endDate': ''
    else if (endDate case final day?)
      'endDate': civilDate(day),
  };

  @override
  String toString() => 'RecurrenceChanges(${toJson().keys.join(', ')})';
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
