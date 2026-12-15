// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'worker.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Worker {

 int get id; int get filialId; String get fullName; String? get phone; String get position; bool get isActive; String? get hiredAt; String? get firedAt;
/// Create a copy of Worker
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkerCopyWith<Worker> get copyWith => _$WorkerCopyWithImpl<Worker>(this as Worker, _$identity);

  /// Serializes this Worker to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Worker;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Worker&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.filialId, _this.filialId) || other.filialId == _this.filialId)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.hiredAt, _this.hiredAt) || other.hiredAt == _this.hiredAt)&&(identical(other.firedAt, _this.firedAt) || other.firedAt == _this.firedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Worker;
  return Object.hash(runtimeType,_this.id,_this.filialId,_this.fullName,_this.phone,_this.position,_this.isActive,_this.hiredAt,_this.firedAt);
}

@override
String toString() {
  final _this = this as Worker;
  return 'Worker(id: ${_this.id}, filialId: ${_this.filialId}, fullName: ${_this.fullName}, phone: ${_this.phone}, position: ${_this.position}, isActive: ${_this.isActive}, hiredAt: ${_this.hiredAt}, firedAt: ${_this.firedAt})';
}


}

/// @nodoc
abstract mixin class $WorkerCopyWith<$Res>  {
  factory $WorkerCopyWith(Worker value, $Res Function(Worker) _then) = _$WorkerCopyWithImpl;
@useResult
$Res call({
 int id, int filialId, String fullName, String? phone, String position, bool isActive, String? hiredAt, String? firedAt
});




}
/// @nodoc
class _$WorkerCopyWithImpl<$Res>
    implements $WorkerCopyWith<$Res> {
  _$WorkerCopyWithImpl(this._self, this._then);

  final Worker _self;
  final $Res Function(Worker) _then;

/// Create a copy of Worker
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? filialId = null,Object? fullName = null,Object? phone = freezed,Object? position = null,Object? isActive = null,Object? hiredAt = freezed,Object? firedAt = freezed,}) {
  return _then(Worker(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,filialId: null == filialId ? _self.filialId : filialId // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,hiredAt: freezed == hiredAt ? _self.hiredAt : hiredAt // ignore: cast_nullable_to_non_nullable
as String?,firedAt: freezed == firedAt ? _self.firedAt : firedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Worker].
extension WorkerPatterns on Worker {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Worker value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Worker() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Worker value)  $default,){
final _that = this;
switch (_that) {
case _Worker():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Worker value)?  $default,){
final _that = this;
switch (_that) {
case _Worker() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int filialId,  String fullName,  String? phone,  String position,  bool isActive,  String? hiredAt,  String? firedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Worker() when $default != null:
return $default(_that.id,_that.filialId,_that.fullName,_that.phone,_that.position,_that.isActive,_that.hiredAt,_that.firedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int filialId,  String fullName,  String? phone,  String position,  bool isActive,  String? hiredAt,  String? firedAt)  $default,) {final _that = this;
switch (_that) {
case _Worker():
return $default(_that.id,_that.filialId,_that.fullName,_that.phone,_that.position,_that.isActive,_that.hiredAt,_that.firedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int filialId,  String fullName,  String? phone,  String position,  bool isActive,  String? hiredAt,  String? firedAt)?  $default,) {final _that = this;
switch (_that) {
case _Worker() when $default != null:
return $default(_that.id,_that.filialId,_that.fullName,_that.phone,_that.position,_that.isActive,_that.hiredAt,_that.firedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Worker extends Worker {
  const _Worker({required this.id, required this.filialId, required this.fullName, this.phone, required this.position, required this.isActive, this.hiredAt, this.firedAt}): super._();
  factory _Worker.fromJson(Map<String, dynamic> json) => _$WorkerFromJson(json);

@override final  int id;
@override final  int filialId;
@override final  String fullName;
@override final  String? phone;
@override final  String position;
@override final  bool isActive;
@override final  String? hiredAt;
@override final  String? firedAt;

/// Create a copy of Worker
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkerCopyWith<_Worker> get copyWith => __$WorkerCopyWithImpl<_Worker>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Worker&&(identical(other.id, id) || other.id == id)&&(identical(other.filialId, filialId) || other.filialId == filialId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.position, position) || other.position == position)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.hiredAt, hiredAt) || other.hiredAt == hiredAt)&&(identical(other.firedAt, firedAt) || other.firedAt == firedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,filialId,fullName,phone,position,isActive,hiredAt,firedAt);
}

@override
String toString() {
    return 'Worker(id: $id, filialId: $filialId, fullName: $fullName, phone: $phone, position: $position, isActive: $isActive, hiredAt: $hiredAt, firedAt: $firedAt)';
}


}

/// @nodoc
abstract mixin class _$WorkerCopyWith<$Res> implements $WorkerCopyWith<$Res> {
  factory _$WorkerCopyWith(_Worker value, $Res Function(_Worker) _then) = __$WorkerCopyWithImpl;
@override @useResult
$Res call({
 int id, int filialId, String fullName, String? phone, String position, bool isActive, String? hiredAt, String? firedAt
});




}
/// @nodoc
class __$WorkerCopyWithImpl<$Res>
    implements _$WorkerCopyWith<$Res> {
  __$WorkerCopyWithImpl(this._self, this._then);

  final _Worker _self;
  final $Res Function(_Worker) _then;

/// Create a copy of Worker
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? filialId = null,Object? fullName = null,Object? phone = freezed,Object? position = null,Object? isActive = null,Object? hiredAt = freezed,Object? firedAt = freezed,}) {
  return _then(_Worker(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,filialId: null == filialId ? _self.filialId : filialId // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,hiredAt: freezed == hiredAt ? _self.hiredAt : hiredAt // ignore: cast_nullable_to_non_nullable
as String?,firedAt: freezed == firedAt ? _self.firedAt : firedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
