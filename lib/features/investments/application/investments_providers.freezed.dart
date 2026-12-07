// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'investments_providers.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MovementsFeedState {

 List<Movement> get items;/// Where the next page starts; null once the last one is in.
 String? get nextCursor; bool get loadingMore; ApiException? get moreError;
/// Create a copy of MovementsFeedState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MovementsFeedStateCopyWith<MovementsFeedState> get copyWith => _$MovementsFeedStateCopyWithImpl<MovementsFeedState>(this as MovementsFeedState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MovementsFeedState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MovementsFeedState&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.nextCursor, _this.nextCursor) || other.nextCursor == _this.nextCursor)&&(identical(other.loadingMore, _this.loadingMore) || other.loadingMore == _this.loadingMore)&&(identical(other.moreError, _this.moreError) || other.moreError == _this.moreError));
}


@override
int get hashCode {
  final _this = this as MovementsFeedState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.nextCursor,_this.loadingMore,_this.moreError);
}

@override
String toString() {
  final _this = this as MovementsFeedState;
  return 'MovementsFeedState(items: ${_this.items}, nextCursor: ${_this.nextCursor}, loadingMore: ${_this.loadingMore}, moreError: ${_this.moreError})';
}


}

/// @nodoc
abstract mixin class $MovementsFeedStateCopyWith<$Res>  {
  factory $MovementsFeedStateCopyWith(MovementsFeedState value, $Res Function(MovementsFeedState) _then) = _$MovementsFeedStateCopyWithImpl;
@useResult
$Res call({
 List<Movement> items, String? nextCursor, bool loadingMore, ApiException? moreError
});




}
/// @nodoc
class _$MovementsFeedStateCopyWithImpl<$Res>
    implements $MovementsFeedStateCopyWith<$Res> {
  _$MovementsFeedStateCopyWithImpl(this._self, this._then);

  final MovementsFeedState _self;
  final $Res Function(MovementsFeedState) _then;

/// Create a copy of MovementsFeedState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? nextCursor = freezed,Object? loadingMore = null,Object? moreError = freezed,}) {
  return _then(MovementsFeedState(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<Movement>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,moreError: freezed == moreError ? _self.moreError : moreError // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}

}


/// Adds pattern-matching-related methods to [MovementsFeedState].
extension MovementsFeedStatePatterns on MovementsFeedState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MovementsFeedState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MovementsFeedState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MovementsFeedState value)  $default,){
final _that = this;
switch (_that) {
case _MovementsFeedState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MovementsFeedState value)?  $default,){
final _that = this;
switch (_that) {
case _MovementsFeedState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Movement> items,  String? nextCursor,  bool loadingMore,  ApiException? moreError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MovementsFeedState() when $default != null:
return $default(_that.items,_that.nextCursor,_that.loadingMore,_that.moreError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Movement> items,  String? nextCursor,  bool loadingMore,  ApiException? moreError)  $default,) {final _that = this;
switch (_that) {
case _MovementsFeedState():
return $default(_that.items,_that.nextCursor,_that.loadingMore,_that.moreError);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Movement> items,  String? nextCursor,  bool loadingMore,  ApiException? moreError)?  $default,) {final _that = this;
switch (_that) {
case _MovementsFeedState() when $default != null:
return $default(_that.items,_that.nextCursor,_that.loadingMore,_that.moreError);case _:
  return null;

}
}

}

/// @nodoc


class _MovementsFeedState extends MovementsFeedState {
  const _MovementsFeedState({required  List<Movement> items, required this.nextCursor, this.loadingMore = false, this.moreError}): _items = items,super._();
  

 final  List<Movement> _items;
@override List<Movement> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// Where the next page starts; null once the last one is in.
@override final  String? nextCursor;
@override@JsonKey() final  bool loadingMore;
@override final  ApiException? moreError;

/// Create a copy of MovementsFeedState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MovementsFeedStateCopyWith<_MovementsFeedState> get copyWith => __$MovementsFeedStateCopyWithImpl<_MovementsFeedState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MovementsFeedState&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.moreError, moreError) || other.moreError == moreError));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),nextCursor,loadingMore,moreError);
}

@override
String toString() {
    return 'MovementsFeedState(items: $items, nextCursor: $nextCursor, loadingMore: $loadingMore, moreError: $moreError)';
}


}

/// @nodoc
abstract mixin class _$MovementsFeedStateCopyWith<$Res> implements $MovementsFeedStateCopyWith<$Res> {
  factory _$MovementsFeedStateCopyWith(_MovementsFeedState value, $Res Function(_MovementsFeedState) _then) = __$MovementsFeedStateCopyWithImpl;
@override @useResult
$Res call({
 List<Movement> items, String? nextCursor, bool loadingMore, ApiException? moreError
});




}
/// @nodoc
class __$MovementsFeedStateCopyWithImpl<$Res>
    implements _$MovementsFeedStateCopyWith<$Res> {
  __$MovementsFeedStateCopyWithImpl(this._self, this._then);

  final _MovementsFeedState _self;
  final $Res Function(_MovementsFeedState) _then;

/// Create a copy of MovementsFeedState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? nextCursor = freezed,Object? loadingMore = null,Object? moreError = freezed,}) {
  return _then(_MovementsFeedState(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<Movement>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,moreError: freezed == moreError ? _self.moreError : moreError // ignore: cast_nullable_to_non_nullable
as ApiException?,
  ));
}


}

// dart format on
