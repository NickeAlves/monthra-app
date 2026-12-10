import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:monthra/core/dates/year_month.dart';
import 'package:monthra/core/json/converters.dart';
import 'package:monthra/core/money/currency.dart';

part 'budget.freezed.dart';
part 'budget.g.dart';

/// How much of a budget the month's expenses took (server
/// `domain.BudgetStatus`): `warning` from its warning share of the limit,
/// the limit itself included; `exceeded` past the limit. What is still
/// scheduled never counts.
enum BudgetStatus {
  ok,
  warning,
  exceeded,

  /// A status this build does not know yet.
  unknown;

  /// Near or past the limit.
  bool get atRisk => this == warning || this == exceeded;
}

/// A month's limit for one expense category (`Budget` in the OpenAPI), in
/// one currency: only expenses in that currency count, never converted.
/// Each month gets a copy of the last month's budgets when it starts, so
/// a change in the current month carries on, one in a past month stays
/// there. A later month is a projection of the current one: no [id].
@freezed
abstract class Budget with _$Budget {
  const factory({
    /// Null on a projected budget (a month still to come).
    required String? id,
    required String categoryId,
    @YearMonthConverter() required YearMonth month,
    @CurrencyConverter() required Currency currency,

    /// In minor units, above zero.
    required int limit,

    /// The share of [limit], in percent (1 to 100), from which it warns.
    required int warnAt,

    /// The month's expenses in the category and currency, future-dated
    /// ones included.
    required int spent,

    /// What the recurrences will still record in the month.
    required int scheduled,

    /// [limit] less [spent]; below zero past the limit.
    required int remaining,
    @JsonKey(unknownEnumValue: BudgetStatus.unknown)
    required BudgetStatus status,
  }) = _Budget;

  const new _();

  factory fromJson(Map<String, Object?> json) => _$BudgetFromJson(json);

  /// A month still to come shows the current month's budgets: read only.
  bool get isProjected => id == null;

  /// [spent] as a share of [limit] (past 1 over the limit).
  double get usage => spent / limit;

  /// [scheduled] as a share of [limit].
  double get scheduledShare => scheduled / limit;
}

/// One currency's budgets of a month added up (`BudgetTotal`).
@freezed
abstract class BudgetTotal with _$BudgetTotal {
  const factory({
    @CurrencyConverter() required Currency currency,
    required int limit,
    required int spent,
    required int scheduled,
    required int remaining,
  }) = _BudgetTotal;

  const new _();

  factory fromJson(Map<String, Object?> json) => _$BudgetTotalFromJson(json);

  double get usage => limit == 0 ? 0 : spent / limit;

  double get scheduledShare => limit == 0 ? 0 : scheduled / limit;
}

/// A month's budgets (`BudgetMonth`, `GET /budgets?month=`): [budgets] in
/// the order they were created, [totals] by currency (alphabetical). A
/// [projected] month is a later one: the current month's budgets with
/// what is already dated in it.
@freezed
abstract class BudgetMonth with _$BudgetMonth {
  const factory({
    @YearMonthConverter() required YearMonth month,
    required bool projected,
    required List<Budget> budgets,
    required List<BudgetTotal> totals,
  }) = _BudgetMonth;

  const new _();

  factory fromJson(Map<String, Object?> json) => _$BudgetMonthFromJson(json);

  /// No budgets, before anyone signs in.
  factory empty(YearMonth month) =>
      BudgetMonth(month: month, projected: false, budgets: [], totals: []);
}

/// Bounds of the budget fields (server `internal/domain/budget.go`).
abstract final class BudgetLimits {
  /// The warning share a budget gets when none is given.
  static const defaultWarnAt = 80;
  static const minWarnAt = 1;
  static const maxWarnAt = 100;

  /// The shares the form offers, in steps of 5; a budget saved with
  /// another one shows it too.
  static const List<int> warnAtChoices = [
    50, 55, 60, 65, 70, 75, 80, 85, 90, 95, 100, //
  ];

  /// [warnAtChoices], with [current] in its place when it is off them.
  static List<int> warnAtChoicesWith(int current) =>
      warnAtChoices.contains(current)
      ? warnAtChoices
      : ([...warnAtChoices, current]..sort());
}

/// A new budget (`BudgetCreate` in the OpenAPI). Only the reader's month
/// or an earlier one takes one (`month: out_of_range` after it), and a
/// category takes one per month whatever the currency
/// (`409 budget_exists`).
@immutable
final class BudgetDraft {
  const new({
    required this.categoryId,
    required this.month,
    required this.currency,
    required this.limit,
    this.warnAt = BudgetLimits.defaultWarnAt,
  });

  final String categoryId;
  final YearMonth month;
  final Currency currency;
  final int limit;
  final int warnAt;

  Map<String, Object?> toJson() => {
    'categoryId': categoryId,
    'month': month.toString(),
    'currency': currency.code,
    'limit': limit,
    if (warnAt != BudgetLimits.defaultWarnAt) 'warnAt': warnAt,
  };

  @override
  String toString() => 'BudgetDraft($month, ${currency.code})';
}

/// A change to a budget (`BudgetPatch`): only what is set goes out. The
/// category, month and currency never change.
@immutable
final class BudgetChanges {
  const new({this.limit, this.warnAt});

  /// What the form's [limit] and [warnAt] change on [before].
  factory between({
    required Budget before,
    required int limit,
    required int warnAt,
  }) => BudgetChanges(
    limit: limit == before.limit ? null : limit,
    warnAt: warnAt == before.warnAt ? null : warnAt,
  );

  final int? limit;
  final int? warnAt;

  bool get isEmpty => limit == null && warnAt == null;

  Map<String, Object?> toJson() => {'limit': ?limit, 'warnAt': ?warnAt};

  @override
  String toString() => 'BudgetChanges(${toJson().keys.join(', ')})';
}
