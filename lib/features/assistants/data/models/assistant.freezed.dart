// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'assistant.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Assistant {

 String get id;/// The name the assistant gives itself: always shown with [clientHost].
 String get clientName;/// The domain the server checked it against.
 String get clientHost; List<String> get scopes; bool get paused; DateTime? get connectedAt;/// Null until it first reads something.
 DateTime? get lastUsedAt;
/// Create a copy of Assistant
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AssistantCopyWith<Assistant> get copyWith => _$AssistantCopyWithImpl<Assistant>(this as Assistant, _$identity);

  /// Serializes this Assistant to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Assistant;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Assistant&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.clientName, _this.clientName) || other.clientName == _this.clientName)&&(identical(other.clientHost, _this.clientHost) || other.clientHost == _this.clientHost)&&const DeepCollectionEquality().equals(other.scopes, _this.scopes)&&(identical(other.paused, _this.paused) || other.paused == _this.paused)&&(identical(other.connectedAt, _this.connectedAt) || other.connectedAt == _this.connectedAt)&&(identical(other.lastUsedAt, _this.lastUsedAt) || other.lastUsedAt == _this.lastUsedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Assistant;
  return Object.hash(runtimeType,_this.id,_this.clientName,_this.clientHost,const DeepCollectionEquality().hash(_this.scopes),_this.paused,_this.connectedAt,_this.lastUsedAt);
}

@override
String toString() {
  final _this = this as Assistant;
  return 'Assistant(id: ${_this.id}, clientName: ${_this.clientName}, clientHost: ${_this.clientHost}, scopes: ${_this.scopes}, paused: ${_this.paused}, connectedAt: ${_this.connectedAt}, lastUsedAt: ${_this.lastUsedAt})';
}


}

/// @nodoc
abstract mixin class $AssistantCopyWith<$Res>  {
  factory $AssistantCopyWith(Assistant value, $Res Function(Assistant) _then) = _$AssistantCopyWithImpl;
@useResult
$Res call({
 String id, String clientName, String clientHost, List<String> scopes, bool paused, DateTime? connectedAt, DateTime? lastUsedAt
});




}
/// @nodoc
class _$AssistantCopyWithImpl<$Res>
    implements $AssistantCopyWith<$Res> {
  _$AssistantCopyWithImpl(this._self, this._then);

  final Assistant _self;
  final $Res Function(Assistant) _then;

/// Create a copy of Assistant
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? clientName = null,Object? clientHost = null,Object? scopes = null,Object? paused = null,Object? connectedAt = freezed,Object? lastUsedAt = freezed,}) {
  return _then(Assistant(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientName: null == clientName ? _self.clientName : clientName // ignore: cast_nullable_to_non_nullable
as String,clientHost: null == clientHost ? _self.clientHost : clientHost // ignore: cast_nullable_to_non_nullable
as String,scopes: null == scopes ? _self.scopes : scopes // ignore: cast_nullable_to_non_nullable
as List<String>,paused: null == paused ? _self.paused : paused // ignore: cast_nullable_to_non_nullable
as bool,connectedAt: freezed == connectedAt ? _self.connectedAt : connectedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastUsedAt: freezed == lastUsedAt ? _self.lastUsedAt : lastUsedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Assistant].
extension AssistantPatterns on Assistant {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Assistant value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Assistant() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Assistant value)  $default,){
final _that = this;
switch (_that) {
case _Assistant():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Assistant value)?  $default,){
final _that = this;
switch (_that) {
case _Assistant() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String clientName,  String clientHost,  List<String> scopes,  bool paused,  DateTime? connectedAt,  DateTime? lastUsedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Assistant() when $default != null:
return $default(_that.id,_that.clientName,_that.clientHost,_that.scopes,_that.paused,_that.connectedAt,_that.lastUsedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String clientName,  String clientHost,  List<String> scopes,  bool paused,  DateTime? connectedAt,  DateTime? lastUsedAt)  $default,) {final _that = this;
switch (_that) {
case _Assistant():
return $default(_that.id,_that.clientName,_that.clientHost,_that.scopes,_that.paused,_that.connectedAt,_that.lastUsedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String clientName,  String clientHost,  List<String> scopes,  bool paused,  DateTime? connectedAt,  DateTime? lastUsedAt)?  $default,) {final _that = this;
switch (_that) {
case _Assistant() when $default != null:
return $default(_that.id,_that.clientName,_that.clientHost,_that.scopes,_that.paused,_that.connectedAt,_that.lastUsedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Assistant implements Assistant {
  const _Assistant({required this.id, required this.clientName, required this.clientHost, required  List<String> scopes, required this.paused, this.connectedAt, this.lastUsedAt}): _scopes = scopes;
  factory _Assistant.fromJson(Map<String, dynamic> json) => _$AssistantFromJson(json);

@override final  String id;
/// The name the assistant gives itself: always shown with [clientHost].
@override final  String clientName;
/// The domain the server checked it against.
@override final  String clientHost;
 final  List<String> _scopes;
@override List<String> get scopes {
  if (_scopes is EqualUnmodifiableListView) return _scopes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_scopes);
}

@override final  bool paused;
@override final  DateTime? connectedAt;
/// Null until it first reads something.
@override final  DateTime? lastUsedAt;

/// Create a copy of Assistant
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AssistantCopyWith<_Assistant> get copyWith => __$AssistantCopyWithImpl<_Assistant>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AssistantToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Assistant&&(identical(other.id, id) || other.id == id)&&(identical(other.clientName, clientName) || other.clientName == clientName)&&(identical(other.clientHost, clientHost) || other.clientHost == clientHost)&&const DeepCollectionEquality().equals(other.scopes, _scopes)&&(identical(other.paused, paused) || other.paused == paused)&&(identical(other.connectedAt, connectedAt) || other.connectedAt == connectedAt)&&(identical(other.lastUsedAt, lastUsedAt) || other.lastUsedAt == lastUsedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,clientName,clientHost,const DeepCollectionEquality().hash(_scopes),paused,connectedAt,lastUsedAt);
}

@override
String toString() {
    return 'Assistant(id: $id, clientName: $clientName, clientHost: $clientHost, scopes: $scopes, paused: $paused, connectedAt: $connectedAt, lastUsedAt: $lastUsedAt)';
}


}

/// @nodoc
abstract mixin class _$AssistantCopyWith<$Res> implements $AssistantCopyWith<$Res> {
  factory _$AssistantCopyWith(_Assistant value, $Res Function(_Assistant) _then) = __$AssistantCopyWithImpl;
@override @useResult
$Res call({
 String id, String clientName, String clientHost, List<String> scopes, bool paused, DateTime? connectedAt, DateTime? lastUsedAt
});




}
/// @nodoc
class __$AssistantCopyWithImpl<$Res>
    implements _$AssistantCopyWith<$Res> {
  __$AssistantCopyWithImpl(this._self, this._then);

  final _Assistant _self;
  final $Res Function(_Assistant) _then;

/// Create a copy of Assistant
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? clientName = null,Object? clientHost = null,Object? scopes = null,Object? paused = null,Object? connectedAt = freezed,Object? lastUsedAt = freezed,}) {
  return _then(_Assistant(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientName: null == clientName ? _self.clientName : clientName // ignore: cast_nullable_to_non_nullable
as String,clientHost: null == clientHost ? _self.clientHost : clientHost // ignore: cast_nullable_to_non_nullable
as String,scopes: null == scopes ? _self._scopes : scopes // ignore: cast_nullable_to_non_nullable
as List<String>,paused: null == paused ? _self.paused : paused // ignore: cast_nullable_to_non_nullable
as bool,connectedAt: freezed == connectedAt ? _self.connectedAt : connectedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastUsedAt: freezed == lastUsedAt ? _self.lastUsedAt : lastUsedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$AssistantList {

 String get mcpUrl; List<Assistant> get assistants;
/// Create a copy of AssistantList
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AssistantListCopyWith<AssistantList> get copyWith => _$AssistantListCopyWithImpl<AssistantList>(this as AssistantList, _$identity);

  /// Serializes this AssistantList to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AssistantList;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AssistantList&&(identical(other.mcpUrl, _this.mcpUrl) || other.mcpUrl == _this.mcpUrl)&&const DeepCollectionEquality().equals(other.assistants, _this.assistants));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AssistantList;
  return Object.hash(runtimeType,_this.mcpUrl,const DeepCollectionEquality().hash(_this.assistants));
}

@override
String toString() {
  final _this = this as AssistantList;
  return 'AssistantList(mcpUrl: ${_this.mcpUrl}, assistants: ${_this.assistants})';
}


}

/// @nodoc
abstract mixin class $AssistantListCopyWith<$Res>  {
  factory $AssistantListCopyWith(AssistantList value, $Res Function(AssistantList) _then) = _$AssistantListCopyWithImpl;
@useResult
$Res call({
 String mcpUrl, List<Assistant> assistants
});




}
/// @nodoc
class _$AssistantListCopyWithImpl<$Res>
    implements $AssistantListCopyWith<$Res> {
  _$AssistantListCopyWithImpl(this._self, this._then);

  final AssistantList _self;
  final $Res Function(AssistantList) _then;

/// Create a copy of AssistantList
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mcpUrl = null,Object? assistants = null,}) {
  return _then(AssistantList(
mcpUrl: null == mcpUrl ? _self.mcpUrl : mcpUrl // ignore: cast_nullable_to_non_nullable
as String,assistants: null == assistants ? _self.assistants : assistants // ignore: cast_nullable_to_non_nullable
as List<Assistant>,
  ));
}

}


/// Adds pattern-matching-related methods to [AssistantList].
extension AssistantListPatterns on AssistantList {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AssistantList value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AssistantList() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AssistantList value)  $default,){
final _that = this;
switch (_that) {
case _AssistantList():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AssistantList value)?  $default,){
final _that = this;
switch (_that) {
case _AssistantList() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String mcpUrl,  List<Assistant> assistants)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AssistantList() when $default != null:
return $default(_that.mcpUrl,_that.assistants);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String mcpUrl,  List<Assistant> assistants)  $default,) {final _that = this;
switch (_that) {
case _AssistantList():
return $default(_that.mcpUrl,_that.assistants);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String mcpUrl,  List<Assistant> assistants)?  $default,) {final _that = this;
switch (_that) {
case _AssistantList() when $default != null:
return $default(_that.mcpUrl,_that.assistants);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AssistantList implements AssistantList {
  const _AssistantList({required this.mcpUrl, required  List<Assistant> assistants}): _assistants = assistants;
  factory _AssistantList.fromJson(Map<String, dynamic> json) => _$AssistantListFromJson(json);

@override final  String mcpUrl;
 final  List<Assistant> _assistants;
@override List<Assistant> get assistants {
  if (_assistants is EqualUnmodifiableListView) return _assistants;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_assistants);
}


/// Create a copy of AssistantList
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AssistantListCopyWith<_AssistantList> get copyWith => __$AssistantListCopyWithImpl<_AssistantList>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AssistantListToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AssistantList&&(identical(other.mcpUrl, mcpUrl) || other.mcpUrl == mcpUrl)&&const DeepCollectionEquality().equals(other.assistants, _assistants));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mcpUrl,const DeepCollectionEquality().hash(_assistants));
}

@override
String toString() {
    return 'AssistantList(mcpUrl: $mcpUrl, assistants: $assistants)';
}


}

/// @nodoc
abstract mixin class _$AssistantListCopyWith<$Res> implements $AssistantListCopyWith<$Res> {
  factory _$AssistantListCopyWith(_AssistantList value, $Res Function(_AssistantList) _then) = __$AssistantListCopyWithImpl;
@override @useResult
$Res call({
 String mcpUrl, List<Assistant> assistants
});




}
/// @nodoc
class __$AssistantListCopyWithImpl<$Res>
    implements _$AssistantListCopyWith<$Res> {
  __$AssistantListCopyWithImpl(this._self, this._then);

  final _AssistantList _self;
  final $Res Function(_AssistantList) _then;

/// Create a copy of AssistantList
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mcpUrl = null,Object? assistants = null,}) {
  return _then(_AssistantList(
mcpUrl: null == mcpUrl ? _self.mcpUrl : mcpUrl // ignore: cast_nullable_to_non_nullable
as String,assistants: null == assistants ? _self._assistants : assistants // ignore: cast_nullable_to_non_nullable
as List<Assistant>,
  ));
}


}


/// @nodoc
mixin _$AssistantRequest {

/// See [Assistant.clientName].
 String get clientName; String get clientHost; List<String> get scopes;
/// Create a copy of AssistantRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AssistantRequestCopyWith<AssistantRequest> get copyWith => _$AssistantRequestCopyWithImpl<AssistantRequest>(this as AssistantRequest, _$identity);

  /// Serializes this AssistantRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AssistantRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AssistantRequest&&(identical(other.clientName, _this.clientName) || other.clientName == _this.clientName)&&(identical(other.clientHost, _this.clientHost) || other.clientHost == _this.clientHost)&&const DeepCollectionEquality().equals(other.scopes, _this.scopes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AssistantRequest;
  return Object.hash(runtimeType,_this.clientName,_this.clientHost,const DeepCollectionEquality().hash(_this.scopes));
}

@override
String toString() {
  final _this = this as AssistantRequest;
  return 'AssistantRequest(clientName: ${_this.clientName}, clientHost: ${_this.clientHost}, scopes: ${_this.scopes})';
}


}

/// @nodoc
abstract mixin class $AssistantRequestCopyWith<$Res>  {
  factory $AssistantRequestCopyWith(AssistantRequest value, $Res Function(AssistantRequest) _then) = _$AssistantRequestCopyWithImpl;
@useResult
$Res call({
 String clientName, String clientHost, List<String> scopes
});




}
/// @nodoc
class _$AssistantRequestCopyWithImpl<$Res>
    implements $AssistantRequestCopyWith<$Res> {
  _$AssistantRequestCopyWithImpl(this._self, this._then);

  final AssistantRequest _self;
  final $Res Function(AssistantRequest) _then;

/// Create a copy of AssistantRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? clientName = null,Object? clientHost = null,Object? scopes = null,}) {
  return _then(AssistantRequest(
clientName: null == clientName ? _self.clientName : clientName // ignore: cast_nullable_to_non_nullable
as String,clientHost: null == clientHost ? _self.clientHost : clientHost // ignore: cast_nullable_to_non_nullable
as String,scopes: null == scopes ? _self.scopes : scopes // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [AssistantRequest].
extension AssistantRequestPatterns on AssistantRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AssistantRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AssistantRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AssistantRequest value)  $default,){
final _that = this;
switch (_that) {
case _AssistantRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AssistantRequest value)?  $default,){
final _that = this;
switch (_that) {
case _AssistantRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String clientName,  String clientHost,  List<String> scopes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AssistantRequest() when $default != null:
return $default(_that.clientName,_that.clientHost,_that.scopes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String clientName,  String clientHost,  List<String> scopes)  $default,) {final _that = this;
switch (_that) {
case _AssistantRequest():
return $default(_that.clientName,_that.clientHost,_that.scopes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String clientName,  String clientHost,  List<String> scopes)?  $default,) {final _that = this;
switch (_that) {
case _AssistantRequest() when $default != null:
return $default(_that.clientName,_that.clientHost,_that.scopes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AssistantRequest implements AssistantRequest {
  const _AssistantRequest({required this.clientName, required this.clientHost, required  List<String> scopes}): _scopes = scopes;
  factory _AssistantRequest.fromJson(Map<String, dynamic> json) => _$AssistantRequestFromJson(json);

/// See [Assistant.clientName].
@override final  String clientName;
@override final  String clientHost;
 final  List<String> _scopes;
@override List<String> get scopes {
  if (_scopes is EqualUnmodifiableListView) return _scopes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_scopes);
}


/// Create a copy of AssistantRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AssistantRequestCopyWith<_AssistantRequest> get copyWith => __$AssistantRequestCopyWithImpl<_AssistantRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AssistantRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AssistantRequest&&(identical(other.clientName, clientName) || other.clientName == clientName)&&(identical(other.clientHost, clientHost) || other.clientHost == clientHost)&&const DeepCollectionEquality().equals(other.scopes, _scopes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,clientName,clientHost,const DeepCollectionEquality().hash(_scopes));
}

@override
String toString() {
    return 'AssistantRequest(clientName: $clientName, clientHost: $clientHost, scopes: $scopes)';
}


}

/// @nodoc
abstract mixin class _$AssistantRequestCopyWith<$Res> implements $AssistantRequestCopyWith<$Res> {
  factory _$AssistantRequestCopyWith(_AssistantRequest value, $Res Function(_AssistantRequest) _then) = __$AssistantRequestCopyWithImpl;
@override @useResult
$Res call({
 String clientName, String clientHost, List<String> scopes
});




}
/// @nodoc
class __$AssistantRequestCopyWithImpl<$Res>
    implements _$AssistantRequestCopyWith<$Res> {
  __$AssistantRequestCopyWithImpl(this._self, this._then);

  final _AssistantRequest _self;
  final $Res Function(_AssistantRequest) _then;

/// Create a copy of AssistantRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? clientName = null,Object? clientHost = null,Object? scopes = null,}) {
  return _then(_AssistantRequest(
clientName: null == clientName ? _self.clientName : clientName // ignore: cast_nullable_to_non_nullable
as String,clientHost: null == clientHost ? _self.clientHost : clientHost // ignore: cast_nullable_to_non_nullable
as String,scopes: null == scopes ? _self._scopes : scopes // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
