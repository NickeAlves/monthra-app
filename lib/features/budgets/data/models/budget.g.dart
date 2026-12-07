// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Budget _$BudgetFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_Budget', json, ($checkedConvert) {
      final val = _Budget(
        id: $checkedConvert('id', (v) => v as String?),
        categoryId: $checkedConvert('categoryId', (v) => v as String),
        month: $checkedConvert(
          'month',
          (v) => const YearMonthConverter().fromJson(v as String),
        ),
        currency: $checkedConvert(
          'currency',
          (v) => const CurrencyConverter().fromJson(v as String),
        ),
        limit: $checkedConvert('limit', (v) => (v as num).toInt()),
        warnAt: $checkedConvert('warnAt', (v) => (v as num).toInt()),
        spent: $checkedConvert('spent', (v) => (v as num).toInt()),
        scheduled: $checkedConvert('scheduled', (v) => (v as num).toInt()),
        remaining: $checkedConvert('remaining', (v) => (v as num).toInt()),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$BudgetStatusEnumMap,
            v,
            unknownValue: BudgetStatus.unknown,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BudgetToJson(_Budget instance) => <String, dynamic>{
  'id': instance.id,
  'categoryId': instance.categoryId,
  'month': const YearMonthConverter().toJson(instance.month),
  'currency': const CurrencyConverter().toJson(instance.currency),
  'limit': instance.limit,
  'warnAt': instance.warnAt,
  'spent': instance.spent,
  'scheduled': instance.scheduled,
  'remaining': instance.remaining,
  'status': _$BudgetStatusEnumMap[instance.status]!,
};

const _$BudgetStatusEnumMap = {
  BudgetStatus.ok: 'ok',
  BudgetStatus.warning: 'warning',
  BudgetStatus.exceeded: 'exceeded',
  BudgetStatus.unknown: 'unknown',
};

_BudgetTotal _$BudgetTotalFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_BudgetTotal', json, ($checkedConvert) {
      final val = _BudgetTotal(
        currency: $checkedConvert(
          'currency',
          (v) => const CurrencyConverter().fromJson(v as String),
        ),
        limit: $checkedConvert('limit', (v) => (v as num).toInt()),
        spent: $checkedConvert('spent', (v) => (v as num).toInt()),
        scheduled: $checkedConvert('scheduled', (v) => (v as num).toInt()),
        remaining: $checkedConvert('remaining', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$BudgetTotalToJson(_BudgetTotal instance) =>
    <String, dynamic>{
      'currency': const CurrencyConverter().toJson(instance.currency),
      'limit': instance.limit,
      'spent': instance.spent,
      'scheduled': instance.scheduled,
      'remaining': instance.remaining,
    };

_BudgetMonth _$BudgetMonthFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_BudgetMonth', json, ($checkedConvert) {
      final val = _BudgetMonth(
        month: $checkedConvert(
          'month',
          (v) => const YearMonthConverter().fromJson(v as String),
        ),
        projected: $checkedConvert('projected', (v) => v as bool),
        budgets: $checkedConvert(
          'budgets',
          (v) => (v as List<dynamic>)
              .map((e) => Budget.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        totals: $checkedConvert(
          'totals',
          (v) => (v as List<dynamic>)
              .map((e) => BudgetTotal.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BudgetMonthToJson(_BudgetMonth instance) =>
    <String, dynamic>{
      'month': const YearMonthConverter().toJson(instance.month),
      'projected': instance.projected,
      'budgets': instance.budgets.map((e) => e.toJson()).toList(),
      'totals': instance.totals.map((e) => e.toJson()).toList(),
    };
