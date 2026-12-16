// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sale.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StockRow {

 int get filialId; int get modelId; String get modelName; int get qty;
/// Create a copy of StockRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StockRowCopyWith<StockRow> get copyWith => _$StockRowCopyWithImpl<StockRow>(this as StockRow, _$identity);

  /// Serializes this StockRow to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StockRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StockRow&&(identical(other.filialId, _this.filialId) || other.filialId == _this.filialId)&&(identical(other.modelId, _this.modelId) || other.modelId == _this.modelId)&&(identical(other.modelName, _this.modelName) || other.modelName == _this.modelName)&&(identical(other.qty, _this.qty) || other.qty == _this.qty));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StockRow;
  return Object.hash(runtimeType,_this.filialId,_this.modelId,_this.modelName,_this.qty);
}

@override
String toString() {
  final _this = this as StockRow;
  return 'StockRow(filialId: ${_this.filialId}, modelId: ${_this.modelId}, modelName: ${_this.modelName}, qty: ${_this.qty})';
}


}

/// @nodoc
abstract mixin class $StockRowCopyWith<$Res>  {
  factory $StockRowCopyWith(StockRow value, $Res Function(StockRow) _then) = _$StockRowCopyWithImpl;
@useResult
$Res call({
 int filialId, int modelId, String modelName, int qty
});




}
/// @nodoc
class _$StockRowCopyWithImpl<$Res>
    implements $StockRowCopyWith<$Res> {
  _$StockRowCopyWithImpl(this._self, this._then);

  final StockRow _self;
  final $Res Function(StockRow) _then;

/// Create a copy of StockRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? filialId = null,Object? modelId = null,Object? modelName = null,Object? qty = null,}) {
  return _then(StockRow(
filialId: null == filialId ? _self.filialId : filialId // ignore: cast_nullable_to_non_nullable
as int,modelId: null == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as int,modelName: null == modelName ? _self.modelName : modelName // ignore: cast_nullable_to_non_nullable
as String,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [StockRow].
extension StockRowPatterns on StockRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StockRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StockRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StockRow value)  $default,){
final _that = this;
switch (_that) {
case _StockRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StockRow value)?  $default,){
final _that = this;
switch (_that) {
case _StockRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int filialId,  int modelId,  String modelName,  int qty)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StockRow() when $default != null:
return $default(_that.filialId,_that.modelId,_that.modelName,_that.qty);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int filialId,  int modelId,  String modelName,  int qty)  $default,) {final _that = this;
switch (_that) {
case _StockRow():
return $default(_that.filialId,_that.modelId,_that.modelName,_that.qty);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int filialId,  int modelId,  String modelName,  int qty)?  $default,) {final _that = this;
switch (_that) {
case _StockRow() when $default != null:
return $default(_that.filialId,_that.modelId,_that.modelName,_that.qty);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StockRow implements StockRow {
  const _StockRow({required this.filialId, required this.modelId, required this.modelName, required this.qty});
  factory _StockRow.fromJson(Map<String, dynamic> json) => _$StockRowFromJson(json);

@override final  int filialId;
@override final  int modelId;
@override final  String modelName;
@override final  int qty;

/// Create a copy of StockRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StockRowCopyWith<_StockRow> get copyWith => __$StockRowCopyWithImpl<_StockRow>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StockRowToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StockRow&&(identical(other.filialId, filialId) || other.filialId == filialId)&&(identical(other.modelId, modelId) || other.modelId == modelId)&&(identical(other.modelName, modelName) || other.modelName == modelName)&&(identical(other.qty, qty) || other.qty == qty));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,filialId,modelId,modelName,qty);
}

@override
String toString() {
    return 'StockRow(filialId: $filialId, modelId: $modelId, modelName: $modelName, qty: $qty)';
}


}

/// @nodoc
abstract mixin class _$StockRowCopyWith<$Res> implements $StockRowCopyWith<$Res> {
  factory _$StockRowCopyWith(_StockRow value, $Res Function(_StockRow) _then) = __$StockRowCopyWithImpl;
@override @useResult
$Res call({
 int filialId, int modelId, String modelName, int qty
});




}
/// @nodoc
class __$StockRowCopyWithImpl<$Res>
    implements _$StockRowCopyWith<$Res> {
  __$StockRowCopyWithImpl(this._self, this._then);

  final _StockRow _self;
  final $Res Function(_StockRow) _then;

/// Create a copy of StockRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filialId = null,Object? modelId = null,Object? modelName = null,Object? qty = null,}) {
  return _then(_StockRow(
filialId: null == filialId ? _self.filialId : filialId // ignore: cast_nullable_to_non_nullable
as int,modelId: null == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as int,modelName: null == modelName ? _self.modelName : modelName // ignore: cast_nullable_to_non_nullable
as String,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$StockMove {

 int get id; int? get filialId; int get modelId; String? get modelName; int get qtyDelta; String get reason; int? get refId; String get date;
/// Create a copy of StockMove
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StockMoveCopyWith<StockMove> get copyWith => _$StockMoveCopyWithImpl<StockMove>(this as StockMove, _$identity);

  /// Serializes this StockMove to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StockMove;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StockMove&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.filialId, _this.filialId) || other.filialId == _this.filialId)&&(identical(other.modelId, _this.modelId) || other.modelId == _this.modelId)&&(identical(other.modelName, _this.modelName) || other.modelName == _this.modelName)&&(identical(other.qtyDelta, _this.qtyDelta) || other.qtyDelta == _this.qtyDelta)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.refId, _this.refId) || other.refId == _this.refId)&&(identical(other.date, _this.date) || other.date == _this.date));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StockMove;
  return Object.hash(runtimeType,_this.id,_this.filialId,_this.modelId,_this.modelName,_this.qtyDelta,_this.reason,_this.refId,_this.date);
}

@override
String toString() {
  final _this = this as StockMove;
  return 'StockMove(id: ${_this.id}, filialId: ${_this.filialId}, modelId: ${_this.modelId}, modelName: ${_this.modelName}, qtyDelta: ${_this.qtyDelta}, reason: ${_this.reason}, refId: ${_this.refId}, date: ${_this.date})';
}


}

/// @nodoc
abstract mixin class $StockMoveCopyWith<$Res>  {
  factory $StockMoveCopyWith(StockMove value, $Res Function(StockMove) _then) = _$StockMoveCopyWithImpl;
@useResult
$Res call({
 int id, int? filialId, int modelId, String? modelName, int qtyDelta, String reason, int? refId, String date
});




}
/// @nodoc
class _$StockMoveCopyWithImpl<$Res>
    implements $StockMoveCopyWith<$Res> {
  _$StockMoveCopyWithImpl(this._self, this._then);

  final StockMove _self;
  final $Res Function(StockMove) _then;

/// Create a copy of StockMove
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? filialId = freezed,Object? modelId = null,Object? modelName = freezed,Object? qtyDelta = null,Object? reason = null,Object? refId = freezed,Object? date = null,}) {
  return _then(StockMove(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,filialId: freezed == filialId ? _self.filialId : filialId // ignore: cast_nullable_to_non_nullable
as int?,modelId: null == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as int,modelName: freezed == modelName ? _self.modelName : modelName // ignore: cast_nullable_to_non_nullable
as String?,qtyDelta: null == qtyDelta ? _self.qtyDelta : qtyDelta // ignore: cast_nullable_to_non_nullable
as int,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,refId: freezed == refId ? _self.refId : refId // ignore: cast_nullable_to_non_nullable
as int?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [StockMove].
extension StockMovePatterns on StockMove {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StockMove value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StockMove() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StockMove value)  $default,){
final _that = this;
switch (_that) {
case _StockMove():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StockMove value)?  $default,){
final _that = this;
switch (_that) {
case _StockMove() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int? filialId,  int modelId,  String? modelName,  int qtyDelta,  String reason,  int? refId,  String date)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StockMove() when $default != null:
return $default(_that.id,_that.filialId,_that.modelId,_that.modelName,_that.qtyDelta,_that.reason,_that.refId,_that.date);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int? filialId,  int modelId,  String? modelName,  int qtyDelta,  String reason,  int? refId,  String date)  $default,) {final _that = this;
switch (_that) {
case _StockMove():
return $default(_that.id,_that.filialId,_that.modelId,_that.modelName,_that.qtyDelta,_that.reason,_that.refId,_that.date);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int? filialId,  int modelId,  String? modelName,  int qtyDelta,  String reason,  int? refId,  String date)?  $default,) {final _that = this;
switch (_that) {
case _StockMove() when $default != null:
return $default(_that.id,_that.filialId,_that.modelId,_that.modelName,_that.qtyDelta,_that.reason,_that.refId,_that.date);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StockMove implements StockMove {
  const _StockMove({required this.id, this.filialId, required this.modelId, this.modelName, required this.qtyDelta, required this.reason, this.refId, required this.date});
  factory _StockMove.fromJson(Map<String, dynamic> json) => _$StockMoveFromJson(json);

@override final  int id;
@override final  int? filialId;
@override final  int modelId;
@override final  String? modelName;
@override final  int qtyDelta;
@override final  String reason;
@override final  int? refId;
@override final  String date;

/// Create a copy of StockMove
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StockMoveCopyWith<_StockMove> get copyWith => __$StockMoveCopyWithImpl<_StockMove>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StockMoveToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StockMove&&(identical(other.id, id) || other.id == id)&&(identical(other.filialId, filialId) || other.filialId == filialId)&&(identical(other.modelId, modelId) || other.modelId == modelId)&&(identical(other.modelName, modelName) || other.modelName == modelName)&&(identical(other.qtyDelta, qtyDelta) || other.qtyDelta == qtyDelta)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.refId, refId) || other.refId == refId)&&(identical(other.date, date) || other.date == date));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,filialId,modelId,modelName,qtyDelta,reason,refId,date);
}

@override
String toString() {
    return 'StockMove(id: $id, filialId: $filialId, modelId: $modelId, modelName: $modelName, qtyDelta: $qtyDelta, reason: $reason, refId: $refId, date: $date)';
}


}

/// @nodoc
abstract mixin class _$StockMoveCopyWith<$Res> implements $StockMoveCopyWith<$Res> {
  factory _$StockMoveCopyWith(_StockMove value, $Res Function(_StockMove) _then) = __$StockMoveCopyWithImpl;
@override @useResult
$Res call({
 int id, int? filialId, int modelId, String? modelName, int qtyDelta, String reason, int? refId, String date
});




}
/// @nodoc
class __$StockMoveCopyWithImpl<$Res>
    implements _$StockMoveCopyWith<$Res> {
  __$StockMoveCopyWithImpl(this._self, this._then);

  final _StockMove _self;
  final $Res Function(_StockMove) _then;

/// Create a copy of StockMove
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? filialId = freezed,Object? modelId = null,Object? modelName = freezed,Object? qtyDelta = null,Object? reason = null,Object? refId = freezed,Object? date = null,}) {
  return _then(_StockMove(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,filialId: freezed == filialId ? _self.filialId : filialId // ignore: cast_nullable_to_non_nullable
as int?,modelId: null == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as int,modelName: freezed == modelName ? _self.modelName : modelName // ignore: cast_nullable_to_non_nullable
as String?,qtyDelta: null == qtyDelta ? _self.qtyDelta : qtyDelta // ignore: cast_nullable_to_non_nullable
as int,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,refId: freezed == refId ? _self.refId : refId // ignore: cast_nullable_to_non_nullable
as int?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$FilialQty {

 int get filialId; int get qty;
/// Create a copy of FilialQty
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FilialQtyCopyWith<FilialQty> get copyWith => _$FilialQtyCopyWithImpl<FilialQty>(this as FilialQty, _$identity);

  /// Serializes this FilialQty to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FilialQty;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FilialQty&&(identical(other.filialId, _this.filialId) || other.filialId == _this.filialId)&&(identical(other.qty, _this.qty) || other.qty == _this.qty));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FilialQty;
  return Object.hash(runtimeType,_this.filialId,_this.qty);
}

@override
String toString() {
  final _this = this as FilialQty;
  return 'FilialQty(filialId: ${_this.filialId}, qty: ${_this.qty})';
}


}

/// @nodoc
abstract mixin class $FilialQtyCopyWith<$Res>  {
  factory $FilialQtyCopyWith(FilialQty value, $Res Function(FilialQty) _then) = _$FilialQtyCopyWithImpl;
@useResult
$Res call({
 int filialId, int qty
});




}
/// @nodoc
class _$FilialQtyCopyWithImpl<$Res>
    implements $FilialQtyCopyWith<$Res> {
  _$FilialQtyCopyWithImpl(this._self, this._then);

  final FilialQty _self;
  final $Res Function(FilialQty) _then;

/// Create a copy of FilialQty
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? filialId = null,Object? qty = null,}) {
  return _then(FilialQty(
filialId: null == filialId ? _self.filialId : filialId // ignore: cast_nullable_to_non_nullable
as int,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [FilialQty].
extension FilialQtyPatterns on FilialQty {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FilialQty value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FilialQty() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FilialQty value)  $default,){
final _that = this;
switch (_that) {
case _FilialQty():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FilialQty value)?  $default,){
final _that = this;
switch (_that) {
case _FilialQty() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int filialId,  int qty)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FilialQty() when $default != null:
return $default(_that.filialId,_that.qty);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int filialId,  int qty)  $default,) {final _that = this;
switch (_that) {
case _FilialQty():
return $default(_that.filialId,_that.qty);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int filialId,  int qty)?  $default,) {final _that = this;
switch (_that) {
case _FilialQty() when $default != null:
return $default(_that.filialId,_that.qty);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FilialQty implements FilialQty {
  const _FilialQty({required this.filialId, required this.qty});
  factory _FilialQty.fromJson(Map<String, dynamic> json) => _$FilialQtyFromJson(json);

@override final  int filialId;
@override final  int qty;

/// Create a copy of FilialQty
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FilialQtyCopyWith<_FilialQty> get copyWith => __$FilialQtyCopyWithImpl<_FilialQty>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FilialQtyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FilialQty&&(identical(other.filialId, filialId) || other.filialId == filialId)&&(identical(other.qty, qty) || other.qty == qty));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,filialId,qty);
}

@override
String toString() {
    return 'FilialQty(filialId: $filialId, qty: $qty)';
}


}

/// @nodoc
abstract mixin class _$FilialQtyCopyWith<$Res> implements $FilialQtyCopyWith<$Res> {
  factory _$FilialQtyCopyWith(_FilialQty value, $Res Function(_FilialQty) _then) = __$FilialQtyCopyWithImpl;
@override @useResult
$Res call({
 int filialId, int qty
});




}
/// @nodoc
class __$FilialQtyCopyWithImpl<$Res>
    implements _$FilialQtyCopyWith<$Res> {
  __$FilialQtyCopyWithImpl(this._self, this._then);

  final _FilialQty _self;
  final $Res Function(_FilialQty) _then;

/// Create a copy of FilialQty
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filialId = null,Object? qty = null,}) {
  return _then(_FilialQty(
filialId: null == filialId ? _self.filialId : filialId // ignore: cast_nullable_to_non_nullable
as int,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$SellerStockRow {

 int get modelId; String get modelName; String? get thumbUrl; int get qty; List<FilialQty> get byFilial; String? get price; String? get currency;
/// Create a copy of SellerStockRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SellerStockRowCopyWith<SellerStockRow> get copyWith => _$SellerStockRowCopyWithImpl<SellerStockRow>(this as SellerStockRow, _$identity);

  /// Serializes this SellerStockRow to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SellerStockRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SellerStockRow&&(identical(other.modelId, _this.modelId) || other.modelId == _this.modelId)&&(identical(other.modelName, _this.modelName) || other.modelName == _this.modelName)&&(identical(other.thumbUrl, _this.thumbUrl) || other.thumbUrl == _this.thumbUrl)&&(identical(other.qty, _this.qty) || other.qty == _this.qty)&&const DeepCollectionEquality().equals(other.byFilial, _this.byFilial)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.currency, _this.currency) || other.currency == _this.currency));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SellerStockRow;
  return Object.hash(runtimeType,_this.modelId,_this.modelName,_this.thumbUrl,_this.qty,const DeepCollectionEquality().hash(_this.byFilial),_this.price,_this.currency);
}

@override
String toString() {
  final _this = this as SellerStockRow;
  return 'SellerStockRow(modelId: ${_this.modelId}, modelName: ${_this.modelName}, thumbUrl: ${_this.thumbUrl}, qty: ${_this.qty}, byFilial: ${_this.byFilial}, price: ${_this.price}, currency: ${_this.currency})';
}


}

/// @nodoc
abstract mixin class $SellerStockRowCopyWith<$Res>  {
  factory $SellerStockRowCopyWith(SellerStockRow value, $Res Function(SellerStockRow) _then) = _$SellerStockRowCopyWithImpl;
@useResult
$Res call({
 int modelId, String modelName, String? thumbUrl, int qty, List<FilialQty> byFilial, String? price, String? currency
});




}
/// @nodoc
class _$SellerStockRowCopyWithImpl<$Res>
    implements $SellerStockRowCopyWith<$Res> {
  _$SellerStockRowCopyWithImpl(this._self, this._then);

  final SellerStockRow _self;
  final $Res Function(SellerStockRow) _then;

/// Create a copy of SellerStockRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? modelId = null,Object? modelName = null,Object? thumbUrl = freezed,Object? qty = null,Object? byFilial = null,Object? price = freezed,Object? currency = freezed,}) {
  return _then(SellerStockRow(
modelId: null == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as int,modelName: null == modelName ? _self.modelName : modelName // ignore: cast_nullable_to_non_nullable
as String,thumbUrl: freezed == thumbUrl ? _self.thumbUrl : thumbUrl // ignore: cast_nullable_to_non_nullable
as String?,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,byFilial: null == byFilial ? _self.byFilial : byFilial // ignore: cast_nullable_to_non_nullable
as List<FilialQty>,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SellerStockRow].
extension SellerStockRowPatterns on SellerStockRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SellerStockRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SellerStockRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SellerStockRow value)  $default,){
final _that = this;
switch (_that) {
case _SellerStockRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SellerStockRow value)?  $default,){
final _that = this;
switch (_that) {
case _SellerStockRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int modelId,  String modelName,  String? thumbUrl,  int qty,  List<FilialQty> byFilial,  String? price,  String? currency)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SellerStockRow() when $default != null:
return $default(_that.modelId,_that.modelName,_that.thumbUrl,_that.qty,_that.byFilial,_that.price,_that.currency);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int modelId,  String modelName,  String? thumbUrl,  int qty,  List<FilialQty> byFilial,  String? price,  String? currency)  $default,) {final _that = this;
switch (_that) {
case _SellerStockRow():
return $default(_that.modelId,_that.modelName,_that.thumbUrl,_that.qty,_that.byFilial,_that.price,_that.currency);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int modelId,  String modelName,  String? thumbUrl,  int qty,  List<FilialQty> byFilial,  String? price,  String? currency)?  $default,) {final _that = this;
switch (_that) {
case _SellerStockRow() when $default != null:
return $default(_that.modelId,_that.modelName,_that.thumbUrl,_that.qty,_that.byFilial,_that.price,_that.currency);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SellerStockRow implements SellerStockRow {
  const _SellerStockRow({required this.modelId, required this.modelName, this.thumbUrl, required this.qty,  List<FilialQty> byFilial = const [], this.price, this.currency}): _byFilial = byFilial;
  factory _SellerStockRow.fromJson(Map<String, dynamic> json) => _$SellerStockRowFromJson(json);

@override final  int modelId;
@override final  String modelName;
@override final  String? thumbUrl;
@override final  int qty;
 final  List<FilialQty> _byFilial;
@override@JsonKey() List<FilialQty> get byFilial {
  if (_byFilial is EqualUnmodifiableListView) return _byFilial;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_byFilial);
}

@override final  String? price;
@override final  String? currency;

/// Create a copy of SellerStockRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SellerStockRowCopyWith<_SellerStockRow> get copyWith => __$SellerStockRowCopyWithImpl<_SellerStockRow>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SellerStockRowToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SellerStockRow&&(identical(other.modelId, modelId) || other.modelId == modelId)&&(identical(other.modelName, modelName) || other.modelName == modelName)&&(identical(other.thumbUrl, thumbUrl) || other.thumbUrl == thumbUrl)&&(identical(other.qty, qty) || other.qty == qty)&&const DeepCollectionEquality().equals(other.byFilial, _byFilial)&&(identical(other.price, price) || other.price == price)&&(identical(other.currency, currency) || other.currency == currency));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,modelId,modelName,thumbUrl,qty,const DeepCollectionEquality().hash(_byFilial),price,currency);
}

@override
String toString() {
    return 'SellerStockRow(modelId: $modelId, modelName: $modelName, thumbUrl: $thumbUrl, qty: $qty, byFilial: $byFilial, price: $price, currency: $currency)';
}


}

/// @nodoc
abstract mixin class _$SellerStockRowCopyWith<$Res> implements $SellerStockRowCopyWith<$Res> {
  factory _$SellerStockRowCopyWith(_SellerStockRow value, $Res Function(_SellerStockRow) _then) = __$SellerStockRowCopyWithImpl;
@override @useResult
$Res call({
 int modelId, String modelName, String? thumbUrl, int qty, List<FilialQty> byFilial, String? price, String? currency
});




}
/// @nodoc
class __$SellerStockRowCopyWithImpl<$Res>
    implements _$SellerStockRowCopyWith<$Res> {
  __$SellerStockRowCopyWithImpl(this._self, this._then);

  final _SellerStockRow _self;
  final $Res Function(_SellerStockRow) _then;

/// Create a copy of SellerStockRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? modelId = null,Object? modelName = null,Object? thumbUrl = freezed,Object? qty = null,Object? byFilial = null,Object? price = freezed,Object? currency = freezed,}) {
  return _then(_SellerStockRow(
modelId: null == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as int,modelName: null == modelName ? _self.modelName : modelName // ignore: cast_nullable_to_non_nullable
as String,thumbUrl: freezed == thumbUrl ? _self.thumbUrl : thumbUrl // ignore: cast_nullable_to_non_nullable
as String?,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,byFilial: null == byFilial ? _self._byFilial : byFilial // ignore: cast_nullable_to_non_nullable
as List<FilialQty>,price: freezed == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$Client {

 int get id; String get fullName; String? get phone; String? get note;
/// Create a copy of Client
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientCopyWith<Client> get copyWith => _$ClientCopyWithImpl<Client>(this as Client, _$identity);

  /// Serializes this Client to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Client;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Client&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.note, _this.note) || other.note == _this.note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Client;
  return Object.hash(runtimeType,_this.id,_this.fullName,_this.phone,_this.note);
}

@override
String toString() {
  final _this = this as Client;
  return 'Client(id: ${_this.id}, fullName: ${_this.fullName}, phone: ${_this.phone}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $ClientCopyWith<$Res>  {
  factory $ClientCopyWith(Client value, $Res Function(Client) _then) = _$ClientCopyWithImpl;
@useResult
$Res call({
 int id, String fullName, String? phone, String? note
});




}
/// @nodoc
class _$ClientCopyWithImpl<$Res>
    implements $ClientCopyWith<$Res> {
  _$ClientCopyWithImpl(this._self, this._then);

  final Client _self;
  final $Res Function(Client) _then;

/// Create a copy of Client
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fullName = null,Object? phone = freezed,Object? note = freezed,}) {
  return _then(Client(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Client].
extension ClientPatterns on Client {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Client value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Client() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Client value)  $default,){
final _that = this;
switch (_that) {
case _Client():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Client value)?  $default,){
final _that = this;
switch (_that) {
case _Client() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String fullName,  String? phone,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Client() when $default != null:
return $default(_that.id,_that.fullName,_that.phone,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String fullName,  String? phone,  String? note)  $default,) {final _that = this;
switch (_that) {
case _Client():
return $default(_that.id,_that.fullName,_that.phone,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String fullName,  String? phone,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _Client() when $default != null:
return $default(_that.id,_that.fullName,_that.phone,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Client implements Client {
  const _Client({required this.id, required this.fullName, this.phone, this.note});
  factory _Client.fromJson(Map<String, dynamic> json) => _$ClientFromJson(json);

@override final  int id;
@override final  String fullName;
@override final  String? phone;
@override final  String? note;

/// Create a copy of Client
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientCopyWith<_Client> get copyWith => __$ClientCopyWithImpl<_Client>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClientToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Client&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,fullName,phone,note);
}

@override
String toString() {
    return 'Client(id: $id, fullName: $fullName, phone: $phone, note: $note)';
}


}

/// @nodoc
abstract mixin class _$ClientCopyWith<$Res> implements $ClientCopyWith<$Res> {
  factory _$ClientCopyWith(_Client value, $Res Function(_Client) _then) = __$ClientCopyWithImpl;
@override @useResult
$Res call({
 int id, String fullName, String? phone, String? note
});




}
/// @nodoc
class __$ClientCopyWithImpl<$Res>
    implements _$ClientCopyWith<$Res> {
  __$ClientCopyWithImpl(this._self, this._then);

  final _Client _self;
  final $Res Function(_Client) _then;

/// Create a copy of Client
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fullName = null,Object? phone = freezed,Object? note = freezed,}) {
  return _then(_Client(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SaleItem {

 int get id; int get modelId; String? get modelName; int get filialId; int get qty; String get price; String get currency; String? get rate; int get priceUzs; int get amountUzs; int? get costUzs; int? get profitUzs;
/// Create a copy of SaleItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SaleItemCopyWith<SaleItem> get copyWith => _$SaleItemCopyWithImpl<SaleItem>(this as SaleItem, _$identity);

  /// Serializes this SaleItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SaleItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SaleItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.modelId, _this.modelId) || other.modelId == _this.modelId)&&(identical(other.modelName, _this.modelName) || other.modelName == _this.modelName)&&(identical(other.filialId, _this.filialId) || other.filialId == _this.filialId)&&(identical(other.qty, _this.qty) || other.qty == _this.qty)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.rate, _this.rate) || other.rate == _this.rate)&&(identical(other.priceUzs, _this.priceUzs) || other.priceUzs == _this.priceUzs)&&(identical(other.amountUzs, _this.amountUzs) || other.amountUzs == _this.amountUzs)&&(identical(other.costUzs, _this.costUzs) || other.costUzs == _this.costUzs)&&(identical(other.profitUzs, _this.profitUzs) || other.profitUzs == _this.profitUzs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SaleItem;
  return Object.hash(runtimeType,_this.id,_this.modelId,_this.modelName,_this.filialId,_this.qty,_this.price,_this.currency,_this.rate,_this.priceUzs,_this.amountUzs,_this.costUzs,_this.profitUzs);
}

@override
String toString() {
  final _this = this as SaleItem;
  return 'SaleItem(id: ${_this.id}, modelId: ${_this.modelId}, modelName: ${_this.modelName}, filialId: ${_this.filialId}, qty: ${_this.qty}, price: ${_this.price}, currency: ${_this.currency}, rate: ${_this.rate}, priceUzs: ${_this.priceUzs}, amountUzs: ${_this.amountUzs}, costUzs: ${_this.costUzs}, profitUzs: ${_this.profitUzs})';
}


}

/// @nodoc
abstract mixin class $SaleItemCopyWith<$Res>  {
  factory $SaleItemCopyWith(SaleItem value, $Res Function(SaleItem) _then) = _$SaleItemCopyWithImpl;
@useResult
$Res call({
 int id, int modelId, String? modelName, int filialId, int qty, String price, String currency, String? rate, int priceUzs, int amountUzs, int? costUzs, int? profitUzs
});




}
/// @nodoc
class _$SaleItemCopyWithImpl<$Res>
    implements $SaleItemCopyWith<$Res> {
  _$SaleItemCopyWithImpl(this._self, this._then);

  final SaleItem _self;
  final $Res Function(SaleItem) _then;

/// Create a copy of SaleItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? modelId = null,Object? modelName = freezed,Object? filialId = null,Object? qty = null,Object? price = null,Object? currency = null,Object? rate = freezed,Object? priceUzs = null,Object? amountUzs = null,Object? costUzs = freezed,Object? profitUzs = freezed,}) {
  return _then(SaleItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,modelId: null == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as int,modelName: freezed == modelName ? _self.modelName : modelName // ignore: cast_nullable_to_non_nullable
as String?,filialId: null == filialId ? _self.filialId : filialId // ignore: cast_nullable_to_non_nullable
as int,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,rate: freezed == rate ? _self.rate : rate // ignore: cast_nullable_to_non_nullable
as String?,priceUzs: null == priceUzs ? _self.priceUzs : priceUzs // ignore: cast_nullable_to_non_nullable
as int,amountUzs: null == amountUzs ? _self.amountUzs : amountUzs // ignore: cast_nullable_to_non_nullable
as int,costUzs: freezed == costUzs ? _self.costUzs : costUzs // ignore: cast_nullable_to_non_nullable
as int?,profitUzs: freezed == profitUzs ? _self.profitUzs : profitUzs // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [SaleItem].
extension SaleItemPatterns on SaleItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SaleItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SaleItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SaleItem value)  $default,){
final _that = this;
switch (_that) {
case _SaleItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SaleItem value)?  $default,){
final _that = this;
switch (_that) {
case _SaleItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int modelId,  String? modelName,  int filialId,  int qty,  String price,  String currency,  String? rate,  int priceUzs,  int amountUzs,  int? costUzs,  int? profitUzs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SaleItem() when $default != null:
return $default(_that.id,_that.modelId,_that.modelName,_that.filialId,_that.qty,_that.price,_that.currency,_that.rate,_that.priceUzs,_that.amountUzs,_that.costUzs,_that.profitUzs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int modelId,  String? modelName,  int filialId,  int qty,  String price,  String currency,  String? rate,  int priceUzs,  int amountUzs,  int? costUzs,  int? profitUzs)  $default,) {final _that = this;
switch (_that) {
case _SaleItem():
return $default(_that.id,_that.modelId,_that.modelName,_that.filialId,_that.qty,_that.price,_that.currency,_that.rate,_that.priceUzs,_that.amountUzs,_that.costUzs,_that.profitUzs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int modelId,  String? modelName,  int filialId,  int qty,  String price,  String currency,  String? rate,  int priceUzs,  int amountUzs,  int? costUzs,  int? profitUzs)?  $default,) {final _that = this;
switch (_that) {
case _SaleItem() when $default != null:
return $default(_that.id,_that.modelId,_that.modelName,_that.filialId,_that.qty,_that.price,_that.currency,_that.rate,_that.priceUzs,_that.amountUzs,_that.costUzs,_that.profitUzs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SaleItem implements SaleItem {
  const _SaleItem({required this.id, required this.modelId, this.modelName, required this.filialId, required this.qty, required this.price, required this.currency, this.rate, required this.priceUzs, required this.amountUzs, this.costUzs, this.profitUzs});
  factory _SaleItem.fromJson(Map<String, dynamic> json) => _$SaleItemFromJson(json);

@override final  int id;
@override final  int modelId;
@override final  String? modelName;
@override final  int filialId;
@override final  int qty;
@override final  String price;
@override final  String currency;
@override final  String? rate;
@override final  int priceUzs;
@override final  int amountUzs;
@override final  int? costUzs;
@override final  int? profitUzs;

/// Create a copy of SaleItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SaleItemCopyWith<_SaleItem> get copyWith => __$SaleItemCopyWithImpl<_SaleItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SaleItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SaleItem&&(identical(other.id, id) || other.id == id)&&(identical(other.modelId, modelId) || other.modelId == modelId)&&(identical(other.modelName, modelName) || other.modelName == modelName)&&(identical(other.filialId, filialId) || other.filialId == filialId)&&(identical(other.qty, qty) || other.qty == qty)&&(identical(other.price, price) || other.price == price)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.rate, rate) || other.rate == rate)&&(identical(other.priceUzs, priceUzs) || other.priceUzs == priceUzs)&&(identical(other.amountUzs, amountUzs) || other.amountUzs == amountUzs)&&(identical(other.costUzs, costUzs) || other.costUzs == costUzs)&&(identical(other.profitUzs, profitUzs) || other.profitUzs == profitUzs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,modelId,modelName,filialId,qty,price,currency,rate,priceUzs,amountUzs,costUzs,profitUzs);
}

@override
String toString() {
    return 'SaleItem(id: $id, modelId: $modelId, modelName: $modelName, filialId: $filialId, qty: $qty, price: $price, currency: $currency, rate: $rate, priceUzs: $priceUzs, amountUzs: $amountUzs, costUzs: $costUzs, profitUzs: $profitUzs)';
}


}

/// @nodoc
abstract mixin class _$SaleItemCopyWith<$Res> implements $SaleItemCopyWith<$Res> {
  factory _$SaleItemCopyWith(_SaleItem value, $Res Function(_SaleItem) _then) = __$SaleItemCopyWithImpl;
@override @useResult
$Res call({
 int id, int modelId, String? modelName, int filialId, int qty, String price, String currency, String? rate, int priceUzs, int amountUzs, int? costUzs, int? profitUzs
});




}
/// @nodoc
class __$SaleItemCopyWithImpl<$Res>
    implements _$SaleItemCopyWith<$Res> {
  __$SaleItemCopyWithImpl(this._self, this._then);

  final _SaleItem _self;
  final $Res Function(_SaleItem) _then;

/// Create a copy of SaleItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? modelId = null,Object? modelName = freezed,Object? filialId = null,Object? qty = null,Object? price = null,Object? currency = null,Object? rate = freezed,Object? priceUzs = null,Object? amountUzs = null,Object? costUzs = freezed,Object? profitUzs = freezed,}) {
  return _then(_SaleItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,modelId: null == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as int,modelName: freezed == modelName ? _self.modelName : modelName // ignore: cast_nullable_to_non_nullable
as String?,filialId: null == filialId ? _self.filialId : filialId // ignore: cast_nullable_to_non_nullable
as int,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,rate: freezed == rate ? _self.rate : rate // ignore: cast_nullable_to_non_nullable
as String?,priceUzs: null == priceUzs ? _self.priceUzs : priceUzs // ignore: cast_nullable_to_non_nullable
as int,amountUzs: null == amountUzs ? _self.amountUzs : amountUzs // ignore: cast_nullable_to_non_nullable
as int,costUzs: freezed == costUzs ? _self.costUzs : costUzs // ignore: cast_nullable_to_non_nullable
as int?,profitUzs: freezed == profitUzs ? _self.profitUzs : profitUzs // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$Sale {

 int get id; int? get clientId; String? get clientName; String get date; int get totalUzs; String get status; String? get note; List<SaleItem> get items; int? get costUzs; int? get profitUzs; String? get cancelledAt;
/// Create a copy of Sale
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SaleCopyWith<Sale> get copyWith => _$SaleCopyWithImpl<Sale>(this as Sale, _$identity);

  /// Serializes this Sale to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Sale;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Sale&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.clientId, _this.clientId) || other.clientId == _this.clientId)&&(identical(other.clientName, _this.clientName) || other.clientName == _this.clientName)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.totalUzs, _this.totalUzs) || other.totalUzs == _this.totalUzs)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.note, _this.note) || other.note == _this.note)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.costUzs, _this.costUzs) || other.costUzs == _this.costUzs)&&(identical(other.profitUzs, _this.profitUzs) || other.profitUzs == _this.profitUzs)&&(identical(other.cancelledAt, _this.cancelledAt) || other.cancelledAt == _this.cancelledAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Sale;
  return Object.hash(runtimeType,_this.id,_this.clientId,_this.clientName,_this.date,_this.totalUzs,_this.status,_this.note,const DeepCollectionEquality().hash(_this.items),_this.costUzs,_this.profitUzs,_this.cancelledAt);
}

@override
String toString() {
  final _this = this as Sale;
  return 'Sale(id: ${_this.id}, clientId: ${_this.clientId}, clientName: ${_this.clientName}, date: ${_this.date}, totalUzs: ${_this.totalUzs}, status: ${_this.status}, note: ${_this.note}, items: ${_this.items}, costUzs: ${_this.costUzs}, profitUzs: ${_this.profitUzs}, cancelledAt: ${_this.cancelledAt})';
}


}

/// @nodoc
abstract mixin class $SaleCopyWith<$Res>  {
  factory $SaleCopyWith(Sale value, $Res Function(Sale) _then) = _$SaleCopyWithImpl;
@useResult
$Res call({
 int id, int? clientId, String? clientName, String date, int totalUzs, String status, String? note, List<SaleItem> items, int? costUzs, int? profitUzs, String? cancelledAt
});




}
/// @nodoc
class _$SaleCopyWithImpl<$Res>
    implements $SaleCopyWith<$Res> {
  _$SaleCopyWithImpl(this._self, this._then);

  final Sale _self;
  final $Res Function(Sale) _then;

/// Create a copy of Sale
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? clientId = freezed,Object? clientName = freezed,Object? date = null,Object? totalUzs = null,Object? status = null,Object? note = freezed,Object? items = null,Object? costUzs = freezed,Object? profitUzs = freezed,Object? cancelledAt = freezed,}) {
  return _then(Sale(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as int?,clientName: freezed == clientName ? _self.clientName : clientName // ignore: cast_nullable_to_non_nullable
as String?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,totalUzs: null == totalUzs ? _self.totalUzs : totalUzs // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<SaleItem>,costUzs: freezed == costUzs ? _self.costUzs : costUzs // ignore: cast_nullable_to_non_nullable
as int?,profitUzs: freezed == profitUzs ? _self.profitUzs : profitUzs // ignore: cast_nullable_to_non_nullable
as int?,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Sale].
extension SalePatterns on Sale {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Sale value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Sale() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Sale value)  $default,){
final _that = this;
switch (_that) {
case _Sale():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Sale value)?  $default,){
final _that = this;
switch (_that) {
case _Sale() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int? clientId,  String? clientName,  String date,  int totalUzs,  String status,  String? note,  List<SaleItem> items,  int? costUzs,  int? profitUzs,  String? cancelledAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Sale() when $default != null:
return $default(_that.id,_that.clientId,_that.clientName,_that.date,_that.totalUzs,_that.status,_that.note,_that.items,_that.costUzs,_that.profitUzs,_that.cancelledAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int? clientId,  String? clientName,  String date,  int totalUzs,  String status,  String? note,  List<SaleItem> items,  int? costUzs,  int? profitUzs,  String? cancelledAt)  $default,) {final _that = this;
switch (_that) {
case _Sale():
return $default(_that.id,_that.clientId,_that.clientName,_that.date,_that.totalUzs,_that.status,_that.note,_that.items,_that.costUzs,_that.profitUzs,_that.cancelledAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int? clientId,  String? clientName,  String date,  int totalUzs,  String status,  String? note,  List<SaleItem> items,  int? costUzs,  int? profitUzs,  String? cancelledAt)?  $default,) {final _that = this;
switch (_that) {
case _Sale() when $default != null:
return $default(_that.id,_that.clientId,_that.clientName,_that.date,_that.totalUzs,_that.status,_that.note,_that.items,_that.costUzs,_that.profitUzs,_that.cancelledAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Sale extends Sale {
  const _Sale({required this.id, this.clientId, this.clientName, required this.date, required this.totalUzs, required this.status, this.note,  List<SaleItem> items = const [], this.costUzs, this.profitUzs, this.cancelledAt}): _items = items,super._();
  factory _Sale.fromJson(Map<String, dynamic> json) => _$SaleFromJson(json);

@override final  int id;
@override final  int? clientId;
@override final  String? clientName;
@override final  String date;
@override final  int totalUzs;
@override final  String status;
@override final  String? note;
 final  List<SaleItem> _items;
@override@JsonKey() List<SaleItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int? costUzs;
@override final  int? profitUzs;
@override final  String? cancelledAt;

/// Create a copy of Sale
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SaleCopyWith<_Sale> get copyWith => __$SaleCopyWithImpl<_Sale>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SaleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Sale&&(identical(other.id, id) || other.id == id)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.clientName, clientName) || other.clientName == clientName)&&(identical(other.date, date) || other.date == date)&&(identical(other.totalUzs, totalUzs) || other.totalUzs == totalUzs)&&(identical(other.status, status) || other.status == status)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.costUzs, costUzs) || other.costUzs == costUzs)&&(identical(other.profitUzs, profitUzs) || other.profitUzs == profitUzs)&&(identical(other.cancelledAt, cancelledAt) || other.cancelledAt == cancelledAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,clientId,clientName,date,totalUzs,status,note,const DeepCollectionEquality().hash(_items),costUzs,profitUzs,cancelledAt);
}

@override
String toString() {
    return 'Sale(id: $id, clientId: $clientId, clientName: $clientName, date: $date, totalUzs: $totalUzs, status: $status, note: $note, items: $items, costUzs: $costUzs, profitUzs: $profitUzs, cancelledAt: $cancelledAt)';
}


}

/// @nodoc
abstract mixin class _$SaleCopyWith<$Res> implements $SaleCopyWith<$Res> {
  factory _$SaleCopyWith(_Sale value, $Res Function(_Sale) _then) = __$SaleCopyWithImpl;
@override @useResult
$Res call({
 int id, int? clientId, String? clientName, String date, int totalUzs, String status, String? note, List<SaleItem> items, int? costUzs, int? profitUzs, String? cancelledAt
});




}
/// @nodoc
class __$SaleCopyWithImpl<$Res>
    implements _$SaleCopyWith<$Res> {
  __$SaleCopyWithImpl(this._self, this._then);

  final _Sale _self;
  final $Res Function(_Sale) _then;

/// Create a copy of Sale
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? clientId = freezed,Object? clientName = freezed,Object? date = null,Object? totalUzs = null,Object? status = null,Object? note = freezed,Object? items = null,Object? costUzs = freezed,Object? profitUzs = freezed,Object? cancelledAt = freezed,}) {
  return _then(_Sale(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as int?,clientName: freezed == clientName ? _self.clientName : clientName // ignore: cast_nullable_to_non_nullable
as String?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,totalUzs: null == totalUzs ? _self.totalUzs : totalUzs // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<SaleItem>,costUzs: freezed == costUzs ? _self.costUzs : costUzs // ignore: cast_nullable_to_non_nullable
as int?,profitUzs: freezed == profitUzs ? _self.profitUzs : profitUzs // ignore: cast_nullable_to_non_nullable
as int?,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
