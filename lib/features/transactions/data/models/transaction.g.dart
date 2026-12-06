// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Installment _$InstallmentFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_Installment', json, ($checkedConvert) {
      final val = _Installment(
        groupId: $checkedConvert('groupId', (v) => v as String),
        number: $checkedConvert('number', (v) => (v as num).toInt()),
        count: $checkedConvert('count', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$InstallmentToJson(_Installment instance) =>
    <String, dynamic>{
      'groupId': instance.groupId,
      'number': instance.number,
      'count': instance.count,
    };

_RecurrenceLink _$RecurrenceLinkFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_RecurrenceLink', json, ($checkedConvert) {
      final val = _RecurrenceLink(
        id: $checkedConvert('id', (v) => v as String),
        occurrenceDate: $checkedConvert(
          'occurrenceDate',
          (v) => const CivilDateConverter().fromJson(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$RecurrenceLinkToJson(
  _RecurrenceLink instance,
) => <String, dynamic>{
  'id': instance.id,
  'occurrenceDate': const CivilDateConverter().toJson(instance.occurrenceDate),
};

_Transaction _$TransactionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('_Transaction', json, ($checkedConvert) {
  final val = _Transaction(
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
    date: $checkedConvert(
      'date',
      (v) => const CivilDateConverter().fromJson(v as String),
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
    description: $checkedConvert('description', (v) => v as String),
    tags: $checkedConvert(
      'tags',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    installment: $checkedConvert(
      'installment',
      (v) => v == null ? null : Installment.fromJson(v as Map<String, dynamic>),
    ),
    recurrence: $checkedConvert(
      'recurrence',
      (v) =>
          v == null ? null : RecurrenceLink.fromJson(v as Map<String, dynamic>),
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

Map<String, dynamic> _$TransactionToJson(_Transaction instance) =>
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
      'date': const CivilDateConverter().toJson(instance.date),
      'invoiceMonth': _$JsonConverterToJson<String, YearMonth>(
        instance.invoiceMonth,
        const YearMonthConverter().toJson,
      ),
      'toInvoiceMonth': _$JsonConverterToJson<String, YearMonth>(
        instance.toInvoiceMonth,
        const YearMonthConverter().toJson,
      ),
      'description': instance.description,
      'tags': instance.tags,
      'installment': instance.installment?.toJson(),
      'recurrence': instance.recurrence?.toJson(),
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

const _$TransactionSourceEnumMap = {
  TransactionSource.manual: 'manual',
  TransactionSource.openFinance: 'open_finance',
  TransactionSource.unknown: 'unknown',
};

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
