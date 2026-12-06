// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transaction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Installment {

 String get groupId; int get number; int get count;
/// Create a copy of Installment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InstallmentCopyWith<Installment> get copyWith => _$InstallmentCopyWithImpl<Installment>(this as Installment, _$identity);

  /// Serializes this Installment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Installment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Installment&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.count, _this.count) || other.count == _this.count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Installment;
  return Object.hash(runtimeType,_this.groupId,_this.number,_this.count);
}

@override
String toString() {
  final _this = this as Installment;
  return 'Installment(groupId: ${_this.groupId}, number: ${_this.number}, count: ${_this.count})';
}


}

/// @nodoc
abstract mixin class $InstallmentCopyWith<$Res>  {
  factory $InstallmentCopyWith(Installment value, $Res Function(Installment) _then) = _$InstallmentCopyWithImpl;
@useResult
$Res call({
 String groupId, int number, int count
});




}
/// @nodoc
class _$InstallmentCopyWithImpl<$Res>
    implements $InstallmentCopyWith<$Res> {
  _$InstallmentCopyWithImpl(this._self, this._then);

  final Installment _self;
  final $Res Function(Installment) _then;

/// Create a copy of Installment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? groupId = null,Object? number = null,Object? count = null,}) {
  return _then(Installment(
groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Installment].
extension InstallmentPatterns on Installment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Installment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Installment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Installment value)  $default,){
final _that = this;
switch (_that) {
case _Installment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Installment value)?  $default,){
final _that = this;
switch (_that) {
case _Installment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String groupId,  int number,  int count)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Installment() when $default != null:
return $default(_that.groupId,_that.number,_that.count);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String groupId,  int number,  int count)  $default,) {final _that = this;
switch (_that) {
case _Installment():
return $default(_that.groupId,_that.number,_that.count);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String groupId,  int number,  int count)?  $default,) {final _that = this;
switch (_that) {
case _Installment() when $default != null:
return $default(_that.groupId,_that.number,_that.count);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Installment implements Installment {
  const _Installment({required this.groupId, required this.number, required this.count});
  factory _Installment.fromJson(Map<String, dynamic> json) => _$InstallmentFromJson(json);

@override final  String groupId;
@override final  int number;
@override final  int count;

/// Create a copy of Installment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InstallmentCopyWith<_Installment> get copyWith => __$InstallmentCopyWithImpl<_Installment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InstallmentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Installment&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.number, number) || other.number == number)&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,groupId,number,count);
}

@override
String toString() {
    return 'Installment(groupId: $groupId, number: $number, count: $count)';
}


}

/// @nodoc
abstract mixin class _$InstallmentCopyWith<$Res> implements $InstallmentCopyWith<$Res> {
  factory _$InstallmentCopyWith(_Installment value, $Res Function(_Installment) _then) = __$InstallmentCopyWithImpl;
@override @useResult
$Res call({
 String groupId, int number, int count
});




}
/// @nodoc
class __$InstallmentCopyWithImpl<$Res>
    implements _$InstallmentCopyWith<$Res> {
  __$InstallmentCopyWithImpl(this._self, this._then);

  final _Installment _self;
  final $Res Function(_Installment) _then;

/// Create a copy of Installment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? groupId = null,Object? number = null,Object? count = null,}) {
  return _then(_Installment(
groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$RecurrenceLink {

 String get id;@CivilDateConverter() DateTime get occurrenceDate;
/// Create a copy of RecurrenceLink
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecurrenceLinkCopyWith<RecurrenceLink> get copyWith => _$RecurrenceLinkCopyWithImpl<RecurrenceLink>(this as RecurrenceLink, _$identity);

  /// Serializes this RecurrenceLink to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RecurrenceLink;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecurrenceLink&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.occurrenceDate, _this.occurrenceDate) || other.occurrenceDate == _this.occurrenceDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RecurrenceLink;
  return Object.hash(runtimeType,_this.id,_this.occurrenceDate);
}

@override
String toString() {
  final _this = this as RecurrenceLink;
  return 'RecurrenceLink(id: ${_this.id}, occurrenceDate: ${_this.occurrenceDate})';
}


}

/// @nodoc
abstract mixin class $RecurrenceLinkCopyWith<$Res>  {
  factory $RecurrenceLinkCopyWith(RecurrenceLink value, $Res Function(RecurrenceLink) _then) = _$RecurrenceLinkCopyWithImpl;
@useResult
$Res call({
 String id,@CivilDateConverter() DateTime occurrenceDate
});




}
/// @nodoc
class _$RecurrenceLinkCopyWithImpl<$Res>
    implements $RecurrenceLinkCopyWith<$Res> {
  _$RecurrenceLinkCopyWithImpl(this._self, this._then);

  final RecurrenceLink _self;
  final $Res Function(RecurrenceLink) _then;

/// Create a copy of RecurrenceLink
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? occurrenceDate = null,}) {
  return _then(RecurrenceLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,occurrenceDate: null == occurrenceDate ? _self.occurrenceDate : occurrenceDate // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [RecurrenceLink].
extension RecurrenceLinkPatterns on RecurrenceLink {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecurrenceLink value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecurrenceLink() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecurrenceLink value)  $default,){
final _that = this;
switch (_that) {
case _RecurrenceLink():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecurrenceLink value)?  $default,){
final _that = this;
switch (_that) {
case _RecurrenceLink() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @CivilDateConverter()  DateTime occurrenceDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecurrenceLink() when $default != null:
return $default(_that.id,_that.occurrenceDate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @CivilDateConverter()  DateTime occurrenceDate)  $default,) {final _that = this;
switch (_that) {
case _RecurrenceLink():
return $default(_that.id,_that.occurrenceDate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @CivilDateConverter()  DateTime occurrenceDate)?  $default,) {final _that = this;
switch (_that) {
case _RecurrenceLink() when $default != null:
return $default(_that.id,_that.occurrenceDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RecurrenceLink implements RecurrenceLink {
  const _RecurrenceLink({required this.id, @CivilDateConverter() required this.occurrenceDate});
  factory _RecurrenceLink.fromJson(Map<String, dynamic> json) => _$RecurrenceLinkFromJson(json);

@override final  String id;
@override@CivilDateConverter() final  DateTime occurrenceDate;

/// Create a copy of RecurrenceLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecurrenceLinkCopyWith<_RecurrenceLink> get copyWith => __$RecurrenceLinkCopyWithImpl<_RecurrenceLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecurrenceLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecurrenceLink&&(identical(other.id, id) || other.id == id)&&(identical(other.occurrenceDate, occurrenceDate) || other.occurrenceDate == occurrenceDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,occurrenceDate);
}

@override
String toString() {
    return 'RecurrenceLink(id: $id, occurrenceDate: $occurrenceDate)';
}


}

/// @nodoc
abstract mixin class _$RecurrenceLinkCopyWith<$Res> implements $RecurrenceLinkCopyWith<$Res> {
  factory _$RecurrenceLinkCopyWith(_RecurrenceLink value, $Res Function(_RecurrenceLink) _then) = __$RecurrenceLinkCopyWithImpl;
@override @useResult
$Res call({
 String id,@CivilDateConverter() DateTime occurrenceDate
});




}
/// @nodoc
class __$RecurrenceLinkCopyWithImpl<$Res>
    implements _$RecurrenceLinkCopyWith<$Res> {
  __$RecurrenceLinkCopyWithImpl(this._self, this._then);

  final _RecurrenceLink _self;
  final $Res Function(_RecurrenceLink) _then;

/// Create a copy of RecurrenceLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? occurrenceDate = null,}) {
  return _then(_RecurrenceLink(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,occurrenceDate: null == occurrenceDate ? _self.occurrenceDate : occurrenceDate // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$Transaction {

 String get id;@JsonKey(unknownEnumValue: TransactionKind.unknown) TransactionKind get kind; String get accountId;@CurrencyConverter() Currency get currency;/// Null on a transfer.
 String? get categoryId; String? get toAccountId;@CurrencyConverter() Currency? get toCurrency; int get amount; int? get toAmount;/// A civil day (local midnight).
@CivilDateConverter() DateTime get date;/// The invoice of the account leg when it is a credit card.
@YearMonthConverter() YearMonth? get invoiceMonth;/// The invoice a transfer to a card pays.
@YearMonthConverter() YearMonth? get toInvoiceMonth; String get description; List<String> get tags; Installment? get installment; RecurrenceLink? get recurrence;@JsonKey(unknownEnumValue: TransactionSource.unknown) TransactionSource get source;
/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionCopyWith<Transaction> get copyWith => _$TransactionCopyWithImpl<Transaction>(this as Transaction, _$identity);

  /// Serializes this Transaction to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Transaction;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Transaction&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.toAccountId, _this.toAccountId) || other.toAccountId == _this.toAccountId)&&(identical(other.toCurrency, _this.toCurrency) || other.toCurrency == _this.toCurrency)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.toAmount, _this.toAmount) || other.toAmount == _this.toAmount)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.invoiceMonth, _this.invoiceMonth) || other.invoiceMonth == _this.invoiceMonth)&&(identical(other.toInvoiceMonth, _this.toInvoiceMonth) || other.toInvoiceMonth == _this.toInvoiceMonth)&&(identical(other.description, _this.description) || other.description == _this.description)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.installment, _this.installment) || other.installment == _this.installment)&&(identical(other.recurrence, _this.recurrence) || other.recurrence == _this.recurrence)&&(identical(other.source, _this.source) || other.source == _this.source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Transaction;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.accountId,_this.currency,_this.categoryId,_this.toAccountId,_this.toCurrency,_this.amount,_this.toAmount,_this.date,_this.invoiceMonth,_this.toInvoiceMonth,_this.description,const DeepCollectionEquality().hash(_this.tags),_this.installment,_this.recurrence,_this.source);
}



}

/// @nodoc
abstract mixin class $TransactionCopyWith<$Res>  {
  factory $TransactionCopyWith(Transaction value, $Res Function(Transaction) _then) = _$TransactionCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(unknownEnumValue: TransactionKind.unknown) TransactionKind kind, String accountId,@CurrencyConverter() Currency currency, String? categoryId, String? toAccountId,@CurrencyConverter() Currency? toCurrency, int amount, int? toAmount,@CivilDateConverter() DateTime date,@YearMonthConverter() YearMonth? invoiceMonth,@YearMonthConverter() YearMonth? toInvoiceMonth, String description, List<String> tags, Installment? installment, RecurrenceLink? recurrence,@JsonKey(unknownEnumValue: TransactionSource.unknown) TransactionSource source
});


$InstallmentCopyWith<$Res>? get installment;$RecurrenceLinkCopyWith<$Res>? get recurrence;

}
/// @nodoc
class _$TransactionCopyWithImpl<$Res>
    implements $TransactionCopyWith<$Res> {
  _$TransactionCopyWithImpl(this._self, this._then);

  final Transaction _self;
  final $Res Function(Transaction) _then;

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? accountId = null,Object? currency = null,Object? categoryId = freezed,Object? toAccountId = freezed,Object? toCurrency = freezed,Object? amount = null,Object? toAmount = freezed,Object? date = null,Object? invoiceMonth = freezed,Object? toInvoiceMonth = freezed,Object? description = null,Object? tags = null,Object? installment = freezed,Object? recurrence = freezed,Object? source = null,}) {
  return _then(Transaction(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TransactionKind,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,toAccountId: freezed == toAccountId ? _self.toAccountId : toAccountId // ignore: cast_nullable_to_non_nullable
as String?,toCurrency: freezed == toCurrency ? _self.toCurrency : toCurrency // ignore: cast_nullable_to_non_nullable
as Currency?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,toAmount: freezed == toAmount ? _self.toAmount : toAmount // ignore: cast_nullable_to_non_nullable
as int?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,invoiceMonth: freezed == invoiceMonth ? _self.invoiceMonth : invoiceMonth // ignore: cast_nullable_to_non_nullable
as YearMonth?,toInvoiceMonth: freezed == toInvoiceMonth ? _self.toInvoiceMonth : toInvoiceMonth // ignore: cast_nullable_to_non_nullable
as YearMonth?,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,installment: freezed == installment ? _self.installment : installment // ignore: cast_nullable_to_non_nullable
as Installment?,recurrence: freezed == recurrence ? _self.recurrence : recurrence // ignore: cast_nullable_to_non_nullable
as RecurrenceLink?,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as TransactionSource,
  ));
}
/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InstallmentCopyWith<$Res>? get installment {
    if (_self.installment == null) {
    return null;
  }

  return $InstallmentCopyWith<$Res>(_self.installment!, (value) {
    return _then(_self.copyWith(installment: value));
  });
}/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecurrenceLinkCopyWith<$Res>? get recurrence {
    if (_self.recurrence == null) {
    return null;
  }

  return $RecurrenceLinkCopyWith<$Res>(_self.recurrence!, (value) {
    return _then(_self.copyWith(recurrence: value));
  });
}
}


/// Adds pattern-matching-related methods to [Transaction].
extension TransactionPatterns on Transaction {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Transaction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Transaction() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Transaction value)  $default,){
final _that = this;
switch (_that) {
case _Transaction():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Transaction value)?  $default,){
final _that = this;
switch (_that) {
case _Transaction() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(unknownEnumValue: TransactionKind.unknown)  TransactionKind kind,  String accountId, @CurrencyConverter()  Currency currency,  String? categoryId,  String? toAccountId, @CurrencyConverter()  Currency? toCurrency,  int amount,  int? toAmount, @CivilDateConverter()  DateTime date, @YearMonthConverter()  YearMonth? invoiceMonth, @YearMonthConverter()  YearMonth? toInvoiceMonth,  String description,  List<String> tags,  Installment? installment,  RecurrenceLink? recurrence, @JsonKey(unknownEnumValue: TransactionSource.unknown)  TransactionSource source)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Transaction() when $default != null:
return $default(_that.id,_that.kind,_that.accountId,_that.currency,_that.categoryId,_that.toAccountId,_that.toCurrency,_that.amount,_that.toAmount,_that.date,_that.invoiceMonth,_that.toInvoiceMonth,_that.description,_that.tags,_that.installment,_that.recurrence,_that.source);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(unknownEnumValue: TransactionKind.unknown)  TransactionKind kind,  String accountId, @CurrencyConverter()  Currency currency,  String? categoryId,  String? toAccountId, @CurrencyConverter()  Currency? toCurrency,  int amount,  int? toAmount, @CivilDateConverter()  DateTime date, @YearMonthConverter()  YearMonth? invoiceMonth, @YearMonthConverter()  YearMonth? toInvoiceMonth,  String description,  List<String> tags,  Installment? installment,  RecurrenceLink? recurrence, @JsonKey(unknownEnumValue: TransactionSource.unknown)  TransactionSource source)  $default,) {final _that = this;
switch (_that) {
case _Transaction():
return $default(_that.id,_that.kind,_that.accountId,_that.currency,_that.categoryId,_that.toAccountId,_that.toCurrency,_that.amount,_that.toAmount,_that.date,_that.invoiceMonth,_that.toInvoiceMonth,_that.description,_that.tags,_that.installment,_that.recurrence,_that.source);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(unknownEnumValue: TransactionKind.unknown)  TransactionKind kind,  String accountId, @CurrencyConverter()  Currency currency,  String? categoryId,  String? toAccountId, @CurrencyConverter()  Currency? toCurrency,  int amount,  int? toAmount, @CivilDateConverter()  DateTime date, @YearMonthConverter()  YearMonth? invoiceMonth, @YearMonthConverter()  YearMonth? toInvoiceMonth,  String description,  List<String> tags,  Installment? installment,  RecurrenceLink? recurrence, @JsonKey(unknownEnumValue: TransactionSource.unknown)  TransactionSource source)?  $default,) {final _that = this;
switch (_that) {
case _Transaction() when $default != null:
return $default(_that.id,_that.kind,_that.accountId,_that.currency,_that.categoryId,_that.toAccountId,_that.toCurrency,_that.amount,_that.toAmount,_that.date,_that.invoiceMonth,_that.toInvoiceMonth,_that.description,_that.tags,_that.installment,_that.recurrence,_that.source);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Transaction extends Transaction {
  const _Transaction({required this.id, @JsonKey(unknownEnumValue: TransactionKind.unknown) required this.kind, required this.accountId, @CurrencyConverter() required this.currency, required this.categoryId, required this.toAccountId, @CurrencyConverter() required this.toCurrency, required this.amount, required this.toAmount, @CivilDateConverter() required this.date, @YearMonthConverter() required this.invoiceMonth, @YearMonthConverter() required this.toInvoiceMonth, required this.description, required  List<String> tags, required this.installment, required this.recurrence, @JsonKey(unknownEnumValue: TransactionSource.unknown) required this.source}): _tags = tags,super._();
  factory _Transaction.fromJson(Map<String, dynamic> json) => _$TransactionFromJson(json);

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
/// A civil day (local midnight).
@override@CivilDateConverter() final  DateTime date;
/// The invoice of the account leg when it is a credit card.
@override@YearMonthConverter() final  YearMonth? invoiceMonth;
/// The invoice a transfer to a card pays.
@override@YearMonthConverter() final  YearMonth? toInvoiceMonth;
@override final  String description;
 final  List<String> _tags;
@override List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override final  Installment? installment;
@override final  RecurrenceLink? recurrence;
@override@JsonKey(unknownEnumValue: TransactionSource.unknown) final  TransactionSource source;

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionCopyWith<_Transaction> get copyWith => __$TransactionCopyWithImpl<_Transaction>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TransactionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Transaction&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.toAccountId, toAccountId) || other.toAccountId == toAccountId)&&(identical(other.toCurrency, toCurrency) || other.toCurrency == toCurrency)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.toAmount, toAmount) || other.toAmount == toAmount)&&(identical(other.date, date) || other.date == date)&&(identical(other.invoiceMonth, invoiceMonth) || other.invoiceMonth == invoiceMonth)&&(identical(other.toInvoiceMonth, toInvoiceMonth) || other.toInvoiceMonth == toInvoiceMonth)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.installment, installment) || other.installment == installment)&&(identical(other.recurrence, recurrence) || other.recurrence == recurrence)&&(identical(other.source, source) || other.source == source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,accountId,currency,categoryId,toAccountId,toCurrency,amount,toAmount,date,invoiceMonth,toInvoiceMonth,description,const DeepCollectionEquality().hash(_tags),installment,recurrence,source);
}



}

/// @nodoc
abstract mixin class _$TransactionCopyWith<$Res> implements $TransactionCopyWith<$Res> {
  factory _$TransactionCopyWith(_Transaction value, $Res Function(_Transaction) _then) = __$TransactionCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(unknownEnumValue: TransactionKind.unknown) TransactionKind kind, String accountId,@CurrencyConverter() Currency currency, String? categoryId, String? toAccountId,@CurrencyConverter() Currency? toCurrency, int amount, int? toAmount,@CivilDateConverter() DateTime date,@YearMonthConverter() YearMonth? invoiceMonth,@YearMonthConverter() YearMonth? toInvoiceMonth, String description, List<String> tags, Installment? installment, RecurrenceLink? recurrence,@JsonKey(unknownEnumValue: TransactionSource.unknown) TransactionSource source
});


@override $InstallmentCopyWith<$Res>? get installment;@override $RecurrenceLinkCopyWith<$Res>? get recurrence;

}
/// @nodoc
class __$TransactionCopyWithImpl<$Res>
    implements _$TransactionCopyWith<$Res> {
  __$TransactionCopyWithImpl(this._self, this._then);

  final _Transaction _self;
  final $Res Function(_Transaction) _then;

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? accountId = null,Object? currency = null,Object? categoryId = freezed,Object? toAccountId = freezed,Object? toCurrency = freezed,Object? amount = null,Object? toAmount = freezed,Object? date = null,Object? invoiceMonth = freezed,Object? toInvoiceMonth = freezed,Object? description = null,Object? tags = null,Object? installment = freezed,Object? recurrence = freezed,Object? source = null,}) {
  return _then(_Transaction(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TransactionKind,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as Currency,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,toAccountId: freezed == toAccountId ? _self.toAccountId : toAccountId // ignore: cast_nullable_to_non_nullable
as String?,toCurrency: freezed == toCurrency ? _self.toCurrency : toCurrency // ignore: cast_nullable_to_non_nullable
as Currency?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,toAmount: freezed == toAmount ? _self.toAmount : toAmount // ignore: cast_nullable_to_non_nullable
as int?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,invoiceMonth: freezed == invoiceMonth ? _self.invoiceMonth : invoiceMonth // ignore: cast_nullable_to_non_nullable
as YearMonth?,toInvoiceMonth: freezed == toInvoiceMonth ? _self.toInvoiceMonth : toInvoiceMonth // ignore: cast_nullable_to_non_nullable
as YearMonth?,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,installment: freezed == installment ? _self.installment : installment // ignore: cast_nullable_to_non_nullable
as Installment?,recurrence: freezed == recurrence ? _self.recurrence : recurrence // ignore: cast_nullable_to_non_nullable
as RecurrenceLink?,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as TransactionSource,
  ));
}

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InstallmentCopyWith<$Res>? get installment {
    if (_self.installment == null) {
    return null;
  }

  return $InstallmentCopyWith<$Res>(_self.installment!, (value) {
    return _then(_self.copyWith(installment: value));
  });
}/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecurrenceLinkCopyWith<$Res>? get recurrence {
    if (_self.recurrence == null) {
    return null;
  }

  return $RecurrenceLinkCopyWith<$Res>(_self.recurrence!, (value) {
    return _then(_self.copyWith(recurrence: value));
  });
}
}

// dart format on
