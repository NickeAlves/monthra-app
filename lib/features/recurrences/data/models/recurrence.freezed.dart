// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recurrence.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Recurrence {

 String get id;@JsonKey(unknownEnumValue: TransactionKind.unknown) TransactionKind get kind; String get accountId;@CurrencyConverter() Currency get currency;/// Null on a transfer.
 String? get categoryId; String? get toAccountId;@CurrencyConverter() Currency? get toCurrency; int get amount; int? get toAmount; String get description; List<String> get tags;@JsonKey(unknownEnumValue: RecurrenceFrequency.unknown) RecurrenceFrequency get frequency; int get interval;@CivilDateConverter() DateTime get startDate;/// The last day an occurrence may fall on; null for no end.
@CivilDateConverter() DateTime? get endDate;/// The next occurrence not created yet; null once it ended.
@CivilDateConverter() DateTime? get nextDate;/// The last occurrence created; null before the first.
@CivilDateConverter() DateTime? get lastDate;@JsonKey(unknownEnumValue: TransactionSource.unknown) TransactionSource get source;
/// Create a copy of Recurrence
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecurrenceCopyWith<Recurrence> get copyWith => _$RecurrenceCopyWithImpl<Recurrence>(this as Recurrence, _$identity);

  /// Serializes this Recurrence to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Recurrence;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Recurrence&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.toAccountId, _this.toAccountId) || other.toAccountId == _this.toAccountId)&&(identical(other.toCurrency, _this.toCurrency) || other.toCurrency == _this.toCurrency)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.toAmount, _this.toAmount) || other.toAmount == _this.toAmount)&&(identical(other.description, _this.description) || other.description == _this.description)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.frequency, _this.frequency) || other.frequency == _this.frequency)&&(identical(other.interval, _this.interval) || other.interval == _this.interval)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.nextDate, _this.nextDate) || other.nextDate == _this.nextDate)&&(identical(other.lastDate, _this.lastDate) || other.lastDate == _this.lastDate)&&(identical(other.source, _this.source) || other.source == _this.source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Recurrence;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.accountId,_this.currency,_this.categoryId,_this.toAccountId,_this.toCurrency,_this.amount,_this.toAmount,_this.description,const DeepCollectionEquality().hash(_this.tags),_this.frequency,_this.interval,_this.startDate,_this.endDate,_this.nextDate,_this.lastDate,_this.source);
}



}

/// @nodoc
abstract mixin class $RecurrenceCopyWith<$Res>  {
  factory $RecurrenceCopyWith(Recurrence value, $Res Function(Recurrence) _then) = _$RecurrenceCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(unknownEnumValue: TransactionKind.unknown) TransactionKind kind, String accountId,@CurrencyConverter() Currency currency, String? categoryId, String? toAccountId,@CurrencyConverter() Currency? toCurrency, int amount, int? toAmount, String description, List<String> tags,@JsonKey(unknownEnumValue: RecurrenceFrequency.unknown) RecurrenceFrequency frequency, int interval,@CivilDateConverter() DateTime startDate,@CivilDateConverter() DateTime? endDate,@CivilDateConverter() DateTime? nextDate,@CivilDateConverter() DateTime? lastDate,@JsonKey(unknownEnumValue: TransactionSource.unknown) TransactionSource source
});




}
/// @nodoc
class _$RecurrenceCopyWithImpl<$Res>
    implements $RecurrenceCopyWith<$Res> {
  _$RecurrenceCopyWithImpl(this._self, this._then);

  final Recurrence _self;
  final $Res Function(Recurrence) _then;

/// Create a copy of Recurrence
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? accountId = null,Object? currency = null,Object? categoryId = freezed,Object? toAccountId = freezed,Object? toCurrency = freezed,Object? amount = null,Object? toAmount = freezed,Object? description = null,Object? tags = null,Object? frequency = null,Object? interval = null,Object? startDate = null,Object? endDate = freezed,Object? nextDate = freezed,Object? lastDate = freezed,Object? source = null,}) {
  return _then(Recurrence(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TransactionKind,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,toAccountId: freezed == toAccountId ? _self.toAccountId : toAccountId // ignore: cast_nullable_to_non_nullable
as String?,toCurrency: freezed == toCurrency ? _self.toCurrency : toCurrency // ignore: cast_nullable_to_non_nullable
as Currency?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,toAmount: freezed == toAmount ? _self.toAmount : toAmount // ignore: cast_nullable_to_non_nullable
as int?,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,frequency: null == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as RecurrenceFrequency,interval: null == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as int,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,nextDate: freezed == nextDate ? _self.nextDate : nextDate // ignore: cast_nullable_to_non_nullable
as DateTime?,lastDate: freezed == lastDate ? _self.lastDate : lastDate // ignore: cast_nullable_to_non_nullable
as DateTime?,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as TransactionSource,
  ));
}

}


/// Adds pattern-matching-related methods to [Recurrence].
extension RecurrencePatterns on Recurrence {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Recurrence value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Recurrence() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Recurrence value)  $default,){
final _that = this;
switch (_that) {
case _Recurrence():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Recurrence value)?  $default,){
final _that = this;
switch (_that) {
case _Recurrence() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(unknownEnumValue: TransactionKind.unknown)  TransactionKind kind,  String accountId, @CurrencyConverter()  Currency currency,  String? categoryId,  String? toAccountId, @CurrencyConverter()  Currency? toCurrency,  int amount,  int? toAmount,  String description,  List<String> tags, @JsonKey(unknownEnumValue: RecurrenceFrequency.unknown)  RecurrenceFrequency frequency,  int interval, @CivilDateConverter()  DateTime startDate, @CivilDateConverter()  DateTime? endDate, @CivilDateConverter()  DateTime? nextDate, @CivilDateConverter()  DateTime? lastDate, @JsonKey(unknownEnumValue: TransactionSource.unknown)  TransactionSource source)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Recurrence() when $default != null:
return $default(_that.id,_that.kind,_that.accountId,_that.currency,_that.categoryId,_that.toAccountId,_that.toCurrency,_that.amount,_that.toAmount,_that.description,_that.tags,_that.frequency,_that.interval,_that.startDate,_that.endDate,_that.nextDate,_that.lastDate,_that.source);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(unknownEnumValue: TransactionKind.unknown)  TransactionKind kind,  String accountId, @CurrencyConverter()  Currency currency,  String? categoryId,  String? toAccountId, @CurrencyConverter()  Currency? toCurrency,  int amount,  int? toAmount,  String description,  List<String> tags, @JsonKey(unknownEnumValue: RecurrenceFrequency.unknown)  RecurrenceFrequency frequency,  int interval, @CivilDateConverter()  DateTime startDate, @CivilDateConverter()  DateTime? endDate, @CivilDateConverter()  DateTime? nextDate, @CivilDateConverter()  DateTime? lastDate, @JsonKey(unknownEnumValue: TransactionSource.unknown)  TransactionSource source)  $default,) {final _that = this;
switch (_that) {
case _Recurrence():
return $default(_that.id,_that.kind,_that.accountId,_that.currency,_that.categoryId,_that.toAccountId,_that.toCurrency,_that.amount,_that.toAmount,_that.description,_that.tags,_that.frequency,_that.interval,_that.startDate,_that.endDate,_that.nextDate,_that.lastDate,_that.source);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(unknownEnumValue: TransactionKind.unknown)  TransactionKind kind,  String accountId, @CurrencyConverter()  Currency currency,  String? categoryId,  String? toAccountId, @CurrencyConverter()  Currency? toCurrency,  int amount,  int? toAmount,  String description,  List<String> tags, @JsonKey(unknownEnumValue: RecurrenceFrequency.unknown)  RecurrenceFrequency frequency,  int interval, @CivilDateConverter()  DateTime startDate, @CivilDateConverter()  DateTime? endDate, @CivilDateConverter()  DateTime? nextDate, @CivilDateConverter()  DateTime? lastDate, @JsonKey(unknownEnumValue: TransactionSource.unknown)  TransactionSource source)?  $default,) {final _that = this;
switch (_that) {
case _Recurrence() when $default != null:
return $default(_that.id,_that.kind,_that.accountId,_that.currency,_that.categoryId,_that.toAccountId,_that.toCurrency,_that.amount,_that.toAmount,_that.description,_that.tags,_that.frequency,_that.interval,_that.startDate,_that.endDate,_that.nextDate,_that.lastDate,_that.source);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Recurrence extends Recurrence {
  const _Recurrence({required this.id, @JsonKey(unknownEnumValue: TransactionKind.unknown) required this.kind, required this.accountId, @CurrencyConverter() required this.currency, required this.categoryId, required this.toAccountId, @CurrencyConverter() required this.toCurrency, required this.amount, required this.toAmount, required this.description, required  List<String> tags, @JsonKey(unknownEnumValue: RecurrenceFrequency.unknown) required this.frequency, required this.interval, @CivilDateConverter() required this.startDate, @CivilDateConverter() required this.endDate, @CivilDateConverter() required this.nextDate, @CivilDateConverter() required this.lastDate, @JsonKey(unknownEnumValue: TransactionSource.unknown) required this.source}): _tags = tags,super._();
  factory _Recurrence.fromJson(Map<String, dynamic> json) => _$RecurrenceFromJson(json);

@override final  String id;
@override@JsonKey(unknownEnumValue: TransactionKind.unknown) final  TransactionKind kind;
@override final  String accountId;
@override@CurrencyConverter() final  Currency currency;
/// Null on a transfer.
@override final  String? categoryId;
@override final  String? toAccountId;
@override@CurrencyConverter() final  Currency? toCurrency;
@override final  int amount;
@override final  int? toAmount;
@override final  String description;
 final  List<String> _tags;
@override List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey(unknownEnumValue: RecurrenceFrequency.unknown) final  RecurrenceFrequency frequency;
@override final  int interval;
@override@CivilDateConverter() final  DateTime startDate;
/// The last day an occurrence may fall on; null for no end.
@override@CivilDateConverter() final  DateTime? endDate;
/// The next occurrence not created yet; null once it ended.
@override@CivilDateConverter() final  DateTime? nextDate;
/// The last occurrence created; null before the first.
@override@CivilDateConverter() final  DateTime? lastDate;
@override@JsonKey(unknownEnumValue: TransactionSource.unknown) final  TransactionSource source;

/// Create a copy of Recurrence
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecurrenceCopyWith<_Recurrence> get copyWith => __$RecurrenceCopyWithImpl<_Recurrence>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecurrenceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Recurrence&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.toAccountId, toAccountId) || other.toAccountId == toAccountId)&&(identical(other.toCurrency, toCurrency) || other.toCurrency == toCurrency)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.toAmount, toAmount) || other.toAmount == toAmount)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.frequency, frequency) || other.frequency == frequency)&&(identical(other.interval, interval) || other.interval == interval)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.nextDate, nextDate) || other.nextDate == nextDate)&&(identical(other.lastDate, lastDate) || other.lastDate == lastDate)&&(identical(other.source, source) || other.source == source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,accountId,currency,categoryId,toAccountId,toCurrency,amount,toAmount,description,const DeepCollectionEquality().hash(_tags),frequency,interval,startDate,endDate,nextDate,lastDate,source);
}



}

/// @nodoc
abstract mixin class _$RecurrenceCopyWith<$Res> implements $RecurrenceCopyWith<$Res> {
  factory _$RecurrenceCopyWith(_Recurrence value, $Res Function(_Recurrence) _then) = __$RecurrenceCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(unknownEnumValue: TransactionKind.unknown) TransactionKind kind, String accountId,@CurrencyConverter() Currency currency, String? categoryId, String? toAccountId,@CurrencyConverter() Currency? toCurrency, int amount, int? toAmount, String description, List<String> tags,@JsonKey(unknownEnumValue: RecurrenceFrequency.unknown) RecurrenceFrequency frequency, int interval,@CivilDateConverter() DateTime startDate,@CivilDateConverter() DateTime? endDate,@CivilDateConverter() DateTime? nextDate,@CivilDateConverter() DateTime? lastDate,@JsonKey(unknownEnumValue: TransactionSource.unknown) TransactionSource source
});




}
/// @nodoc
class __$RecurrenceCopyWithImpl<$Res>
    implements _$RecurrenceCopyWith<$Res> {
  __$RecurrenceCopyWithImpl(this._self, this._then);

  final _Recurrence _self;
  final $Res Function(_Recurrence) _then;

/// Create a copy of Recurrence
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? accountId = null,Object? currency = null,Object? categoryId = freezed,Object? toAccountId = freezed,Object? toCurrency = freezed,Object? amount = null,Object? toAmount = freezed,Object? description = null,Object? tags = null,Object? frequency = null,Object? interval = null,Object? startDate = null,Object? endDate = freezed,Object? nextDate = freezed,Object? lastDate = freezed,Object? source = null,}) {
  return _then(_Recurrence(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TransactionKind,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,toAccountId: freezed == toAccountId ? _self.toAccountId : toAccountId // ignore: cast_nullable_to_non_nullable
as String?,toCurrency: freezed == toCurrency ? _self.toCurrency : toCurrency // ignore: cast_nullable_to_non_nullable
as Currency?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,toAmount: freezed == toAmount ? _self.toAmount : toAmount // ignore: cast_nullable_to_non_nullable
as int?,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,frequency: null == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as RecurrenceFrequency,interval: null == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as int,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: freezed == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime?,nextDate: freezed == nextDate ? _self.nextDate : nextDate // ignore: cast_nullable_to_non_nullable
as DateTime?,lastDate: freezed == lastDate ? _self.lastDate : lastDate // ignore: cast_nullable_to_non_nullable
as DateTime?,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as TransactionSource,
  ));
}


}


/// @nodoc
mixin _$UpcomingOccurrence {

 String get recurrenceId;@CivilDateConverter() DateTime get date;@JsonKey(unknownEnumValue: TransactionKind.unknown) TransactionKind get kind; String get accountId;@CurrencyConverter() Currency get currency; String? get categoryId; String? get toAccountId;@CurrencyConverter() Currency? get toCurrency; int get amount; int? get toAmount; String get description; List<String> get tags;@YearMonthConverter() YearMonth? get invoiceMonth;@YearMonthConverter() YearMonth? get toInvoiceMonth;
/// Create a copy of UpcomingOccurrence
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpcomingOccurrenceCopyWith<UpcomingOccurrence> get copyWith => _$UpcomingOccurrenceCopyWithImpl<UpcomingOccurrence>(this as UpcomingOccurrence, _$identity);

  /// Serializes this UpcomingOccurrence to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpcomingOccurrence;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpcomingOccurrence&&(identical(other.recurrenceId, _this.recurrenceId) || other.recurrenceId == _this.recurrenceId)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.toAccountId, _this.toAccountId) || other.toAccountId == _this.toAccountId)&&(identical(other.toCurrency, _this.toCurrency) || other.toCurrency == _this.toCurrency)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.toAmount, _this.toAmount) || other.toAmount == _this.toAmount)&&(identical(other.description, _this.description) || other.description == _this.description)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.invoiceMonth, _this.invoiceMonth) || other.invoiceMonth == _this.invoiceMonth)&&(identical(other.toInvoiceMonth, _this.toInvoiceMonth) || other.toInvoiceMonth == _this.toInvoiceMonth));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpcomingOccurrence;
  return Object.hash(runtimeType,_this.recurrenceId,_this.date,_this.kind,_this.accountId,_this.currency,_this.categoryId,_this.toAccountId,_this.toCurrency,_this.amount,_this.toAmount,_this.description,const DeepCollectionEquality().hash(_this.tags),_this.invoiceMonth,_this.toInvoiceMonth);
}



}

/// @nodoc
abstract mixin class $UpcomingOccurrenceCopyWith<$Res>  {
  factory $UpcomingOccurrenceCopyWith(UpcomingOccurrence value, $Res Function(UpcomingOccurrence) _then) = _$UpcomingOccurrenceCopyWithImpl;
@useResult
$Res call({
 String recurrenceId,@CivilDateConverter() DateTime date,@JsonKey(unknownEnumValue: TransactionKind.unknown) TransactionKind kind, String accountId,@CurrencyConverter() Currency currency, String? categoryId, String? toAccountId,@CurrencyConverter() Currency? toCurrency, int amount, int? toAmount, String description, List<String> tags,@YearMonthConverter() YearMonth? invoiceMonth,@YearMonthConverter() YearMonth? toInvoiceMonth
});




}
/// @nodoc
class _$UpcomingOccurrenceCopyWithImpl<$Res>
    implements $UpcomingOccurrenceCopyWith<$Res> {
  _$UpcomingOccurrenceCopyWithImpl(this._self, this._then);

  final UpcomingOccurrence _self;
  final $Res Function(UpcomingOccurrence) _then;

/// Create a copy of UpcomingOccurrence
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? recurrenceId = null,Object? date = null,Object? kind = null,Object? accountId = null,Object? currency = null,Object? categoryId = freezed,Object? toAccountId = freezed,Object? toCurrency = freezed,Object? amount = null,Object? toAmount = freezed,Object? description = null,Object? tags = null,Object? invoiceMonth = freezed,Object? toInvoiceMonth = freezed,}) {
  return _then(UpcomingOccurrence(
recurrenceId: null == recurrenceId ? _self.recurrenceId : recurrenceId // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TransactionKind,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,toAccountId: freezed == toAccountId ? _self.toAccountId : toAccountId // ignore: cast_nullable_to_non_nullable
as String?,toCurrency: freezed == toCurrency ? _self.toCurrency : toCurrency // ignore: cast_nullable_to_non_nullable
as Currency?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,toAmount: freezed == toAmount ? _self.toAmount : toAmount // ignore: cast_nullable_to_non_nullable
as int?,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,invoiceMonth: freezed == invoiceMonth ? _self.invoiceMonth : invoiceMonth // ignore: cast_nullable_to_non_nullable
as YearMonth?,toInvoiceMonth: freezed == toInvoiceMonth ? _self.toInvoiceMonth : toInvoiceMonth // ignore: cast_nullable_to_non_nullable
as YearMonth?,
  ));
}

}


/// Adds pattern-matching-related methods to [UpcomingOccurrence].
extension UpcomingOccurrencePatterns on UpcomingOccurrence {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpcomingOccurrence value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpcomingOccurrence() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpcomingOccurrence value)  $default,){
final _that = this;
switch (_that) {
case _UpcomingOccurrence():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpcomingOccurrence value)?  $default,){
final _that = this;
switch (_that) {
case _UpcomingOccurrence() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String recurrenceId, @CivilDateConverter()  DateTime date, @JsonKey(unknownEnumValue: TransactionKind.unknown)  TransactionKind kind,  String accountId, @CurrencyConverter()  Currency currency,  String? categoryId,  String? toAccountId, @CurrencyConverter()  Currency? toCurrency,  int amount,  int? toAmount,  String description,  List<String> tags, @YearMonthConverter()  YearMonth? invoiceMonth, @YearMonthConverter()  YearMonth? toInvoiceMonth)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpcomingOccurrence() when $default != null:
return $default(_that.recurrenceId,_that.date,_that.kind,_that.accountId,_that.currency,_that.categoryId,_that.toAccountId,_that.toCurrency,_that.amount,_that.toAmount,_that.description,_that.tags,_that.invoiceMonth,_that.toInvoiceMonth);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String recurrenceId, @CivilDateConverter()  DateTime date, @JsonKey(unknownEnumValue: TransactionKind.unknown)  TransactionKind kind,  String accountId, @CurrencyConverter()  Currency currency,  String? categoryId,  String? toAccountId, @CurrencyConverter()  Currency? toCurrency,  int amount,  int? toAmount,  String description,  List<String> tags, @YearMonthConverter()  YearMonth? invoiceMonth, @YearMonthConverter()  YearMonth? toInvoiceMonth)  $default,) {final _that = this;
switch (_that) {
case _UpcomingOccurrence():
return $default(_that.recurrenceId,_that.date,_that.kind,_that.accountId,_that.currency,_that.categoryId,_that.toAccountId,_that.toCurrency,_that.amount,_that.toAmount,_that.description,_that.tags,_that.invoiceMonth,_that.toInvoiceMonth);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String recurrenceId, @CivilDateConverter()  DateTime date, @JsonKey(unknownEnumValue: TransactionKind.unknown)  TransactionKind kind,  String accountId, @CurrencyConverter()  Currency currency,  String? categoryId,  String? toAccountId, @CurrencyConverter()  Currency? toCurrency,  int amount,  int? toAmount,  String description,  List<String> tags, @YearMonthConverter()  YearMonth? invoiceMonth, @YearMonthConverter()  YearMonth? toInvoiceMonth)?  $default,) {final _that = this;
switch (_that) {
case _UpcomingOccurrence() when $default != null:
return $default(_that.recurrenceId,_that.date,_that.kind,_that.accountId,_that.currency,_that.categoryId,_that.toAccountId,_that.toCurrency,_that.amount,_that.toAmount,_that.description,_that.tags,_that.invoiceMonth,_that.toInvoiceMonth);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpcomingOccurrence extends UpcomingOccurrence {
  const _UpcomingOccurrence({required this.recurrenceId, @CivilDateConverter() required this.date, @JsonKey(unknownEnumValue: TransactionKind.unknown) required this.kind, required this.accountId, @CurrencyConverter() required this.currency, required this.categoryId, required this.toAccountId, @CurrencyConverter() required this.toCurrency, required this.amount, required this.toAmount, required this.description, required  List<String> tags, @YearMonthConverter() required this.invoiceMonth, @YearMonthConverter() required this.toInvoiceMonth}): _tags = tags,super._();
  factory _UpcomingOccurrence.fromJson(Map<String, dynamic> json) => _$UpcomingOccurrenceFromJson(json);

@override final  String recurrenceId;
@override@CivilDateConverter() final  DateTime date;
@override@JsonKey(unknownEnumValue: TransactionKind.unknown) final  TransactionKind kind;
@override final  String accountId;
@override@CurrencyConverter() final  Currency currency;
@override final  String? categoryId;
@override final  String? toAccountId;
@override@CurrencyConverter() final  Currency? toCurrency;
@override final  int amount;
@override final  int? toAmount;
@override final  String description;
 final  List<String> _tags;
@override List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@YearMonthConverter() final  YearMonth? invoiceMonth;
@override@YearMonthConverter() final  YearMonth? toInvoiceMonth;

/// Create a copy of UpcomingOccurrence
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpcomingOccurrenceCopyWith<_UpcomingOccurrence> get copyWith => __$UpcomingOccurrenceCopyWithImpl<_UpcomingOccurrence>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpcomingOccurrenceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpcomingOccurrence&&(identical(other.recurrenceId, recurrenceId) || other.recurrenceId == recurrenceId)&&(identical(other.date, date) || other.date == date)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.toAccountId, toAccountId) || other.toAccountId == toAccountId)&&(identical(other.toCurrency, toCurrency) || other.toCurrency == toCurrency)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.toAmount, toAmount) || other.toAmount == toAmount)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.invoiceMonth, invoiceMonth) || other.invoiceMonth == invoiceMonth)&&(identical(other.toInvoiceMonth, toInvoiceMonth) || other.toInvoiceMonth == toInvoiceMonth));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,recurrenceId,date,kind,accountId,currency,categoryId,toAccountId,toCurrency,amount,toAmount,description,const DeepCollectionEquality().hash(_tags),invoiceMonth,toInvoiceMonth);
}



}

/// @nodoc
abstract mixin class _$UpcomingOccurrenceCopyWith<$Res> implements $UpcomingOccurrenceCopyWith<$Res> {
  factory _$UpcomingOccurrenceCopyWith(_UpcomingOccurrence value, $Res Function(_UpcomingOccurrence) _then) = __$UpcomingOccurrenceCopyWithImpl;
@override @useResult
$Res call({
 String recurrenceId,@CivilDateConverter() DateTime date,@JsonKey(unknownEnumValue: TransactionKind.unknown) TransactionKind kind, String accountId,@CurrencyConverter() Currency currency, String? categoryId, String? toAccountId,@CurrencyConverter() Currency? toCurrency, int amount, int? toAmount, String description, List<String> tags,@YearMonthConverter() YearMonth? invoiceMonth,@YearMonthConverter() YearMonth? toInvoiceMonth
});




}
/// @nodoc
class __$UpcomingOccurrenceCopyWithImpl<$Res>
    implements _$UpcomingOccurrenceCopyWith<$Res> {
  __$UpcomingOccurrenceCopyWithImpl(this._self, this._then);

  final _UpcomingOccurrence _self;
  final $Res Function(_UpcomingOccurrence) _then;

/// Create a copy of UpcomingOccurrence
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? recurrenceId = null,Object? date = null,Object? kind = null,Object? accountId = null,Object? currency = null,Object? categoryId = freezed,Object? toAccountId = freezed,Object? toCurrency = freezed,Object? amount = null,Object? toAmount = freezed,Object? description = null,Object? tags = null,Object? invoiceMonth = freezed,Object? toInvoiceMonth = freezed,}) {
  return _then(_UpcomingOccurrence(
recurrenceId: null == recurrenceId ? _self.recurrenceId : recurrenceId // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TransactionKind,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,toAccountId: freezed == toAccountId ? _self.toAccountId : toAccountId // ignore: cast_nullable_to_non_nullable
as String?,toCurrency: freezed == toCurrency ? _self.toCurrency : toCurrency // ignore: cast_nullable_to_non_nullable
as Currency?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,toAmount: freezed == toAmount ? _self.toAmount : toAmount // ignore: cast_nullable_to_non_nullable
as int?,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,invoiceMonth: freezed == invoiceMonth ? _self.invoiceMonth : invoiceMonth // ignore: cast_nullable_to_non_nullable
as YearMonth?,toInvoiceMonth: freezed == toInvoiceMonth ? _self.toInvoiceMonth : toInvoiceMonth // ignore: cast_nullable_to_non_nullable
as YearMonth?,
  ));
}


}

// dart format on
