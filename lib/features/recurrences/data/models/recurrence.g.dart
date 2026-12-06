// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurrence.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Recurrence _$RecurrenceFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_Recurrence', json, ($checkedConvert) {
      final val = _Recurrence(
        id: $checkedConvert('id', (v) => v as String),
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(
            _$TransactionKindEnumMap,
            v,
            unknownValue: TransactionKind.unknown,
          ),
        ),
        accountId: $checkedConvert('accountId', (v) => v as String),
        currency: $checkedConvert(
          'currency',
          (v) => const CurrencyConverter().fromJson(v as String),
        ),
        categoryId: $checkedConvert('categoryId', (v) => v as String?),
        toAccountId: $checkedConvert('toAccountId', (v) => v as String?),
        toCurrency: $checkedConvert(
          'toCurrency',
          (v) => _$JsonConverterFromJson<String, Currency>(
            v,
            const CurrencyConverter().fromJson,
          ),
        ),
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
        toAmount: $checkedConvert('toAmount', (v) => (v as num?)?.toInt()),
        description: $checkedConvert('description', (v) => v as String),
        tags: $checkedConvert(
          'tags',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        frequency: $checkedConvert(
          'frequency',
          (v) => $enumDecode(
            _$RecurrenceFrequencyEnumMap,
            v,
            unknownValue: RecurrenceFrequency.unknown,
          ),
        ),
        interval: $checkedConvert('interval', (v) => (v as num).toInt()),
        startDate: $checkedConvert(
          'startDate',
          (v) => const CivilDateConverter().fromJson(v as String),
        ),
        endDate: $checkedConvert(
          'endDate',
          (v) => _$JsonConverterFromJson<String, DateTime>(
            v,
            const CivilDateConverter().fromJson,
          ),
        ),
        nextDate: $checkedConvert(
          'nextDate',
          (v) => _$JsonConverterFromJson<String, DateTime>(
            v,
            const CivilDateConverter().fromJson,
          ),
        ),
        lastDate: $checkedConvert(
          'lastDate',
          (v) => _$JsonConverterFromJson<String, DateTime>(
            v,
            const CivilDateConverter().fromJson,
          ),
        ),
        source: $checkedConvert(
          'source',
          (v) => $enumDecode(
            _$TransactionSourceEnumMap,
            v,
            unknownValue: TransactionSource.unknown,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$RecurrenceToJson(_Recurrence instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': _$TransactionKindEnumMap[instance.kind]!,
      'accountId': instance.accountId,
      'currency': const CurrencyConverter().toJson(instance.currency),
      'categoryId': instance.categoryId,
      'toAccountId': instance.toAccountId,
      'toCurrency': _$JsonConverterToJson<String, Currency>(
        instance.toCurrency,
        const CurrencyConverter().toJson,
      ),
      'amount': instance.amount,
      'toAmount': instance.toAmount,
      'description': instance.description,
      'tags': instance.tags,
      'frequency': _$RecurrenceFrequencyEnumMap[instance.frequency]!,
      'interval': instance.interval,
      'startDate': const CivilDateConverter().toJson(instance.startDate),
      'endDate': _$JsonConverterToJson<String, DateTime>(
        instance.endDate,
        const CivilDateConverter().toJson,
      ),
      'nextDate': _$JsonConverterToJson<String, DateTime>(
        instance.nextDate,
        const CivilDateConverter().toJson,
      ),
      'lastDate': _$JsonConverterToJson<String, DateTime>(
        instance.lastDate,
        const CivilDateConverter().toJson,
      ),
      'source': _$TransactionSourceEnumMap[instance.source]!,
    };

const _$TransactionKindEnumMap = {
  TransactionKind.expense: 'expense',
  TransactionKind.income: 'income',
  TransactionKind.transfer: 'transfer',
  TransactionKind.unknown: 'unknown',
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

const _$RecurrenceFrequencyEnumMap = {
  RecurrenceFrequency.daily: 'daily',
  RecurrenceFrequency.weekly: 'weekly',
  RecurrenceFrequency.monthly: 'monthly',
  RecurrenceFrequency.yearly: 'yearly',
  RecurrenceFrequency.unknown: 'unknown',
};

const _$TransactionSourceEnumMap = {
  TransactionSource.manual: 'manual',
  TransactionSource.openFinance: 'open_finance',
  TransactionSource.unknown: 'unknown',
};

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);

_UpcomingOccurrence _$UpcomingOccurrenceFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_UpcomingOccurrence', json, ($checkedConvert) {
      final val = _UpcomingOccurrence(
        recurrenceId: $checkedConvert('recurrenceId', (v) => v as String),
        date: $checkedConvert(
          'date',
          (v) => const CivilDateConverter().fromJson(v as String),
        ),
        kind: $checkedConvert(
          'kind',
          (v) => $enumDecode(
            _$TransactionKindEnumMap,
            v,
            unknownValue: TransactionKind.unknown,
          ),
        ),
        accountId: $checkedConvert('accountId', (v) => v as String),
        currency: $checkedConvert(
          'currency',
          (v) => const CurrencyConverter().fromJson(v as String),
        ),
        categoryId: $checkedConvert('categoryId', (v) => v as String?),
        toAccountId: $checkedConvert('toAccountId', (v) => v as String?),
        toCurrency: $checkedConvert(
          'toCurrency',
          (v) => _$JsonConverterFromJson<String, Currency>(
            v,
            const CurrencyConverter().fromJson,
          ),
        ),
        amount: $checkedConvert('amount', (v) => (v as num).toInt()),
        toAmount: $checkedConvert('toAmount', (v) => (v as num?)?.toInt()),
        description: $checkedConvert('description', (v) => v as String),
        tags: $checkedConvert(
          'tags',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
        invoiceMonth: $checkedConvert(
          'invoiceMonth',
          (v) => _$JsonConverterFromJson<String, YearMonth>(
            v,
            const YearMonthConverter().fromJson,
          ),
        ),
        toInvoiceMonth: $checkedConvert(
          'toInvoiceMonth',
          (v) => _$JsonConverterFromJson<String, YearMonth>(
            v,
            const YearMonthConverter().fromJson,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$UpcomingOccurrenceToJson(_UpcomingOccurrence instance) =>
    <String, dynamic>{
      'recurrenceId': instance.recurrenceId,
      'date': const CivilDateConverter().toJson(instance.date),
      'kind': _$TransactionKindEnumMap[instance.kind]!,
      'accountId': instance.accountId,
      'currency': const CurrencyConverter().toJson(instance.currency),
      'categoryId': instance.categoryId,
      'toAccountId': instance.toAccountId,
      'toCurrency': _$JsonConverterToJson<String, Currency>(
        instance.toCurrency,
        const CurrencyConverter().toJson,
      ),
      'amount': instance.amount,
      'toAmount': instance.toAmount,
      'description': instance.description,
      'tags': instance.tags,
      'invoiceMonth': _$JsonConverterToJson<String, YearMonth>(
        instance.invoiceMonth,
        const YearMonthConverter().toJson,
      ),
      'toInvoiceMonth': _$JsonConverterToJson<String, YearMonth>(
        instance.toInvoiceMonth,
        const YearMonthConverter().toJson,
      ),
    };
