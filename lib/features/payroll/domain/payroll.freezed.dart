// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payroll.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PayrollRow {

 int get workerId; String get fullName; int get filialId; String get position; bool get isActive; int get openingUzs; int get qty; int get earnedUzs; int get advancesUzs; int get paidUzs; int get closingUzs;
/// Create a copy of PayrollRow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollRowCopyWith<PayrollRow> get copyWith => _$PayrollRowCopyWithImpl<PayrollRow>(this as PayrollRow, _$identity);

  /// Serializes this PayrollRow to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PayrollRow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PayrollRow&&(identical(other.workerId, _this.workerId) || other.workerId == _this.workerId)&&(identical(other.fullName, _this.fullName) || other.fullName == _this.fullName)&&(identical(other.filialId, _this.filialId) || other.filialId == _this.filialId)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.openingUzs, _this.openingUzs) || other.openingUzs == _this.openingUzs)&&(identical(other.qty, _this.qty) || other.qty == _this.qty)&&(identical(other.earnedUzs, _this.earnedUzs) || other.earnedUzs == _this.earnedUzs)&&(identical(other.advancesUzs, _this.advancesUzs) || other.advancesUzs == _this.advancesUzs)&&(identical(other.paidUzs, _this.paidUzs) || other.paidUzs == _this.paidUzs)&&(identical(other.closingUzs, _this.closingUzs) || other.closingUzs == _this.closingUzs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PayrollRow;
  return Object.hash(runtimeType,_this.workerId,_this.fullName,_this.filialId,_this.position,_this.isActive,_this.openingUzs,_this.qty,_this.earnedUzs,_this.advancesUzs,_this.paidUzs,_this.closingUzs);
}

@override
String toString() {
  final _this = this as PayrollRow;
  return 'PayrollRow(workerId: ${_this.workerId}, fullName: ${_this.fullName}, filialId: ${_this.filialId}, position: ${_this.position}, isActive: ${_this.isActive}, openingUzs: ${_this.openingUzs}, qty: ${_this.qty}, earnedUzs: ${_this.earnedUzs}, advancesUzs: ${_this.advancesUzs}, paidUzs: ${_this.paidUzs}, closingUzs: ${_this.closingUzs})';
}


}

/// @nodoc
abstract mixin class $PayrollRowCopyWith<$Res>  {
  factory $PayrollRowCopyWith(PayrollRow value, $Res Function(PayrollRow) _then) = _$PayrollRowCopyWithImpl;
@useResult
$Res call({
 int workerId, String fullName, int filialId, String position, bool isActive, int openingUzs, int qty, int earnedUzs, int advancesUzs, int paidUzs, int closingUzs
});




}
/// @nodoc
class _$PayrollRowCopyWithImpl<$Res>
    implements $PayrollRowCopyWith<$Res> {
  _$PayrollRowCopyWithImpl(this._self, this._then);

  final PayrollRow _self;
  final $Res Function(PayrollRow) _then;

/// Create a copy of PayrollRow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? workerId = null,Object? fullName = null,Object? filialId = null,Object? position = null,Object? isActive = null,Object? openingUzs = null,Object? qty = null,Object? earnedUzs = null,Object? advancesUzs = null,Object? paidUzs = null,Object? closingUzs = null,}) {
  return _then(PayrollRow(
workerId: null == workerId ? _self.workerId : workerId // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,filialId: null == filialId ? _self.filialId : filialId // ignore: cast_nullable_to_non_nullable
as int,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,openingUzs: null == openingUzs ? _self.openingUzs : openingUzs // ignore: cast_nullable_to_non_nullable
as int,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,earnedUzs: null == earnedUzs ? _self.earnedUzs : earnedUzs // ignore: cast_nullable_to_non_nullable
as int,advancesUzs: null == advancesUzs ? _self.advancesUzs : advancesUzs // ignore: cast_nullable_to_non_nullable
as int,paidUzs: null == paidUzs ? _self.paidUzs : paidUzs // ignore: cast_nullable_to_non_nullable
as int,closingUzs: null == closingUzs ? _self.closingUzs : closingUzs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PayrollRow].
extension PayrollRowPatterns on PayrollRow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PayrollRow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PayrollRow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PayrollRow value)  $default,){
final _that = this;
switch (_that) {
case _PayrollRow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PayrollRow value)?  $default,){
final _that = this;
switch (_that) {
case _PayrollRow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int workerId,  String fullName,  int filialId,  String position,  bool isActive,  int openingUzs,  int qty,  int earnedUzs,  int advancesUzs,  int paidUzs,  int closingUzs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PayrollRow() when $default != null:
return $default(_that.workerId,_that.fullName,_that.filialId,_that.position,_that.isActive,_that.openingUzs,_that.qty,_that.earnedUzs,_that.advancesUzs,_that.paidUzs,_that.closingUzs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int workerId,  String fullName,  int filialId,  String position,  bool isActive,  int openingUzs,  int qty,  int earnedUzs,  int advancesUzs,  int paidUzs,  int closingUzs)  $default,) {final _that = this;
switch (_that) {
case _PayrollRow():
return $default(_that.workerId,_that.fullName,_that.filialId,_that.position,_that.isActive,_that.openingUzs,_that.qty,_that.earnedUzs,_that.advancesUzs,_that.paidUzs,_that.closingUzs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int workerId,  String fullName,  int filialId,  String position,  bool isActive,  int openingUzs,  int qty,  int earnedUzs,  int advancesUzs,  int paidUzs,  int closingUzs)?  $default,) {final _that = this;
switch (_that) {
case _PayrollRow() when $default != null:
return $default(_that.workerId,_that.fullName,_that.filialId,_that.position,_that.isActive,_that.openingUzs,_that.qty,_that.earnedUzs,_that.advancesUzs,_that.paidUzs,_that.closingUzs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PayrollRow extends PayrollRow {
  const _PayrollRow({required this.workerId, required this.fullName, required this.filialId, required this.position, required this.isActive, required this.openingUzs, required this.qty, required this.earnedUzs, required this.advancesUzs, required this.paidUzs, required this.closingUzs}): super._();
  factory _PayrollRow.fromJson(Map<String, dynamic> json) => _$PayrollRowFromJson(json);

@override final  int workerId;
@override final  String fullName;
@override final  int filialId;
@override final  String position;
@override final  bool isActive;
@override final  int openingUzs;
@override final  int qty;
@override final  int earnedUzs;
@override final  int advancesUzs;
@override final  int paidUzs;
@override final  int closingUzs;

/// Create a copy of PayrollRow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollRowCopyWith<_PayrollRow> get copyWith => __$PayrollRowCopyWithImpl<_PayrollRow>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PayrollRowToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PayrollRow&&(identical(other.workerId, workerId) || other.workerId == workerId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.filialId, filialId) || other.filialId == filialId)&&(identical(other.position, position) || other.position == position)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.openingUzs, openingUzs) || other.openingUzs == openingUzs)&&(identical(other.qty, qty) || other.qty == qty)&&(identical(other.earnedUzs, earnedUzs) || other.earnedUzs == earnedUzs)&&(identical(other.advancesUzs, advancesUzs) || other.advancesUzs == advancesUzs)&&(identical(other.paidUzs, paidUzs) || other.paidUzs == paidUzs)&&(identical(other.closingUzs, closingUzs) || other.closingUzs == closingUzs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,workerId,fullName,filialId,position,isActive,openingUzs,qty,earnedUzs,advancesUzs,paidUzs,closingUzs);
}

@override
String toString() {
    return 'PayrollRow(workerId: $workerId, fullName: $fullName, filialId: $filialId, position: $position, isActive: $isActive, openingUzs: $openingUzs, qty: $qty, earnedUzs: $earnedUzs, advancesUzs: $advancesUzs, paidUzs: $paidUzs, closingUzs: $closingUzs)';
}


}

/// @nodoc
abstract mixin class _$PayrollRowCopyWith<$Res> implements $PayrollRowCopyWith<$Res> {
  factory _$PayrollRowCopyWith(_PayrollRow value, $Res Function(_PayrollRow) _then) = __$PayrollRowCopyWithImpl;
@override @useResult
$Res call({
 int workerId, String fullName, int filialId, String position, bool isActive, int openingUzs, int qty, int earnedUzs, int advancesUzs, int paidUzs, int closingUzs
});




}
/// @nodoc
class __$PayrollRowCopyWithImpl<$Res>
    implements _$PayrollRowCopyWith<$Res> {
  __$PayrollRowCopyWithImpl(this._self, this._then);

  final _PayrollRow _self;
  final $Res Function(_PayrollRow) _then;

/// Create a copy of PayrollRow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? workerId = null,Object? fullName = null,Object? filialId = null,Object? position = null,Object? isActive = null,Object? openingUzs = null,Object? qty = null,Object? earnedUzs = null,Object? advancesUzs = null,Object? paidUzs = null,Object? closingUzs = null,}) {
  return _then(_PayrollRow(
workerId: null == workerId ? _self.workerId : workerId // ignore: cast_nullable_to_non_nullable
as int,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,filialId: null == filialId ? _self.filialId : filialId // ignore: cast_nullable_to_non_nullable
as int,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as String,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,openingUzs: null == openingUzs ? _self.openingUzs : openingUzs // ignore: cast_nullable_to_non_nullable
as int,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,earnedUzs: null == earnedUzs ? _self.earnedUzs : earnedUzs // ignore: cast_nullable_to_non_nullable
as int,advancesUzs: null == advancesUzs ? _self.advancesUzs : advancesUzs // ignore: cast_nullable_to_non_nullable
as int,paidUzs: null == paidUzs ? _self.paidUzs : paidUzs // ignore: cast_nullable_to_non_nullable
as int,closingUzs: null == closingUzs ? _self.closingUzs : closingUzs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Payroll {

 String get month; int? get filialId; List<PayrollRow> get rows; Map<String, dynamic> get totals;
/// Create a copy of Payroll
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PayrollCopyWith<Payroll> get copyWith => _$PayrollCopyWithImpl<Payroll>(this as Payroll, _$identity);

  /// Serializes this Payroll to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Payroll;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Payroll&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.filialId, _this.filialId) || other.filialId == _this.filialId)&&const DeepCollectionEquality().equals(other.rows, _this.rows)&&const DeepCollectionEquality().equals(other.totals, _this.totals));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Payroll;
  return Object.hash(runtimeType,_this.month,_this.filialId,const DeepCollectionEquality().hash(_this.rows),const DeepCollectionEquality().hash(_this.totals));
}

@override
String toString() {
  final _this = this as Payroll;
  return 'Payroll(month: ${_this.month}, filialId: ${_this.filialId}, rows: ${_this.rows}, totals: ${_this.totals})';
}


}

/// @nodoc
abstract mixin class $PayrollCopyWith<$Res>  {
  factory $PayrollCopyWith(Payroll value, $Res Function(Payroll) _then) = _$PayrollCopyWithImpl;
@useResult
$Res call({
 String month, int? filialId, List<PayrollRow> rows, Map<String, dynamic> totals
});




}
/// @nodoc
class _$PayrollCopyWithImpl<$Res>
    implements $PayrollCopyWith<$Res> {
  _$PayrollCopyWithImpl(this._self, this._then);

  final Payroll _self;
  final $Res Function(Payroll) _then;

/// Create a copy of Payroll
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? month = null,Object? filialId = freezed,Object? rows = null,Object? totals = null,}) {
  return _then(Payroll(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,filialId: freezed == filialId ? _self.filialId : filialId // ignore: cast_nullable_to_non_nullable
as int?,rows: null == rows ? _self.rows : rows // ignore: cast_nullable_to_non_nullable
as List<PayrollRow>,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

}


/// Adds pattern-matching-related methods to [Payroll].
extension PayrollPatterns on Payroll {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Payroll value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Payroll() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Payroll value)  $default,){
final _that = this;
switch (_that) {
case _Payroll():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Payroll value)?  $default,){
final _that = this;
switch (_that) {
case _Payroll() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String month,  int? filialId,  List<PayrollRow> rows,  Map<String, dynamic> totals)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Payroll() when $default != null:
return $default(_that.month,_that.filialId,_that.rows,_that.totals);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String month,  int? filialId,  List<PayrollRow> rows,  Map<String, dynamic> totals)  $default,) {final _that = this;
switch (_that) {
case _Payroll():
return $default(_that.month,_that.filialId,_that.rows,_that.totals);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String month,  int? filialId,  List<PayrollRow> rows,  Map<String, dynamic> totals)?  $default,) {final _that = this;
switch (_that) {
case _Payroll() when $default != null:
return $default(_that.month,_that.filialId,_that.rows,_that.totals);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Payroll implements Payroll {
  const _Payroll({required this.month, this.filialId,  List<PayrollRow> rows = const [],  Map<String, dynamic> totals = const {}}): _rows = rows,_totals = totals;
  factory _Payroll.fromJson(Map<String, dynamic> json) => _$PayrollFromJson(json);

@override final  String month;
@override final  int? filialId;
 final  List<PayrollRow> _rows;
@override@JsonKey() List<PayrollRow> get rows {
  if (_rows is EqualUnmodifiableListView) return _rows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rows);
}

 final  Map<String, dynamic> _totals;
@override@JsonKey() Map<String, dynamic> get totals {
  if (_totals is EqualUnmodifiableMapView) return _totals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_totals);
}


/// Create a copy of Payroll
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PayrollCopyWith<_Payroll> get copyWith => __$PayrollCopyWithImpl<_Payroll>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PayrollToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Payroll&&(identical(other.month, month) || other.month == month)&&(identical(other.filialId, filialId) || other.filialId == filialId)&&const DeepCollectionEquality().equals(other.rows, _rows)&&const DeepCollectionEquality().equals(other.totals, _totals));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,month,filialId,const DeepCollectionEquality().hash(_rows),const DeepCollectionEquality().hash(_totals));
}

@override
String toString() {
    return 'Payroll(month: $month, filialId: $filialId, rows: $rows, totals: $totals)';
}


}

/// @nodoc
abstract mixin class _$PayrollCopyWith<$Res> implements $PayrollCopyWith<$Res> {
  factory _$PayrollCopyWith(_Payroll value, $Res Function(_Payroll) _then) = __$PayrollCopyWithImpl;
@override @useResult
$Res call({
 String month, int? filialId, List<PayrollRow> rows, Map<String, dynamic> totals
});




}
/// @nodoc
class __$PayrollCopyWithImpl<$Res>
    implements _$PayrollCopyWith<$Res> {
  __$PayrollCopyWithImpl(this._self, this._then);

  final _Payroll _self;
  final $Res Function(_Payroll) _then;

/// Create a copy of Payroll
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? month = null,Object? filialId = freezed,Object? rows = null,Object? totals = null,}) {
  return _then(_Payroll(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,filialId: freezed == filialId ? _self.filialId : filialId // ignore: cast_nullable_to_non_nullable
as int?,rows: null == rows ? _self._rows : rows // ignore: cast_nullable_to_non_nullable
as List<PayrollRow>,totals: null == totals ? _self._totals : totals // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}


}


/// @nodoc
mixin _$WorkLine {

 int get id; String get date; int get batchId; String get batchCode; String? get modelName; String get stage; String get stageName; int get qty; int get rateUzs; int get amountUzs;
/// Create a copy of WorkLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkLineCopyWith<WorkLine> get copyWith => _$WorkLineCopyWithImpl<WorkLine>(this as WorkLine, _$identity);

  /// Serializes this WorkLine to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorkLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkLine&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.batchId, _this.batchId) || other.batchId == _this.batchId)&&(identical(other.batchCode, _this.batchCode) || other.batchCode == _this.batchCode)&&(identical(other.modelName, _this.modelName) || other.modelName == _this.modelName)&&(identical(other.stage, _this.stage) || other.stage == _this.stage)&&(identical(other.stageName, _this.stageName) || other.stageName == _this.stageName)&&(identical(other.qty, _this.qty) || other.qty == _this.qty)&&(identical(other.rateUzs, _this.rateUzs) || other.rateUzs == _this.rateUzs)&&(identical(other.amountUzs, _this.amountUzs) || other.amountUzs == _this.amountUzs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorkLine;
  return Object.hash(runtimeType,_this.id,_this.date,_this.batchId,_this.batchCode,_this.modelName,_this.stage,_this.stageName,_this.qty,_this.rateUzs,_this.amountUzs);
}

@override
String toString() {
  final _this = this as WorkLine;
  return 'WorkLine(id: ${_this.id}, date: ${_this.date}, batchId: ${_this.batchId}, batchCode: ${_this.batchCode}, modelName: ${_this.modelName}, stage: ${_this.stage}, stageName: ${_this.stageName}, qty: ${_this.qty}, rateUzs: ${_this.rateUzs}, amountUzs: ${_this.amountUzs})';
}


}

/// @nodoc
abstract mixin class $WorkLineCopyWith<$Res>  {
  factory $WorkLineCopyWith(WorkLine value, $Res Function(WorkLine) _then) = _$WorkLineCopyWithImpl;
@useResult
$Res call({
 int id, String date, int batchId, String batchCode, String? modelName, String stage, String stageName, int qty, int rateUzs, int amountUzs
});




}
/// @nodoc
class _$WorkLineCopyWithImpl<$Res>
    implements $WorkLineCopyWith<$Res> {
  _$WorkLineCopyWithImpl(this._self, this._then);

  final WorkLine _self;
  final $Res Function(WorkLine) _then;

/// Create a copy of WorkLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? date = null,Object? batchId = null,Object? batchCode = null,Object? modelName = freezed,Object? stage = null,Object? stageName = null,Object? qty = null,Object? rateUzs = null,Object? amountUzs = null,}) {
  return _then(WorkLine(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,batchId: null == batchId ? _self.batchId : batchId // ignore: cast_nullable_to_non_nullable
as int,batchCode: null == batchCode ? _self.batchCode : batchCode // ignore: cast_nullable_to_non_nullable
as String,modelName: freezed == modelName ? _self.modelName : modelName // ignore: cast_nullable_to_non_nullable
as String?,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as String,stageName: null == stageName ? _self.stageName : stageName // ignore: cast_nullable_to_non_nullable
as String,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,rateUzs: null == rateUzs ? _self.rateUzs : rateUzs // ignore: cast_nullable_to_non_nullable
as int,amountUzs: null == amountUzs ? _self.amountUzs : amountUzs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkLine].
extension WorkLinePatterns on WorkLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkLine value)  $default,){
final _that = this;
switch (_that) {
case _WorkLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkLine value)?  $default,){
final _that = this;
switch (_that) {
case _WorkLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String date,  int batchId,  String batchCode,  String? modelName,  String stage,  String stageName,  int qty,  int rateUzs,  int amountUzs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkLine() when $default != null:
return $default(_that.id,_that.date,_that.batchId,_that.batchCode,_that.modelName,_that.stage,_that.stageName,_that.qty,_that.rateUzs,_that.amountUzs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String date,  int batchId,  String batchCode,  String? modelName,  String stage,  String stageName,  int qty,  int rateUzs,  int amountUzs)  $default,) {final _that = this;
switch (_that) {
case _WorkLine():
return $default(_that.id,_that.date,_that.batchId,_that.batchCode,_that.modelName,_that.stage,_that.stageName,_that.qty,_that.rateUzs,_that.amountUzs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String date,  int batchId,  String batchCode,  String? modelName,  String stage,  String stageName,  int qty,  int rateUzs,  int amountUzs)?  $default,) {final _that = this;
switch (_that) {
case _WorkLine() when $default != null:
return $default(_that.id,_that.date,_that.batchId,_that.batchCode,_that.modelName,_that.stage,_that.stageName,_that.qty,_that.rateUzs,_that.amountUzs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorkLine implements WorkLine {
  const _WorkLine({required this.id, required this.date, required this.batchId, required this.batchCode, this.modelName, required this.stage, required this.stageName, required this.qty, required this.rateUzs, required this.amountUzs});
  factory _WorkLine.fromJson(Map<String, dynamic> json) => _$WorkLineFromJson(json);

@override final  int id;
@override final  String date;
@override final  int batchId;
@override final  String batchCode;
@override final  String? modelName;
@override final  String stage;
@override final  String stageName;
@override final  int qty;
@override final  int rateUzs;
@override final  int amountUzs;

/// Create a copy of WorkLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkLineCopyWith<_WorkLine> get copyWith => __$WorkLineCopyWithImpl<_WorkLine>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkLineToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkLine&&(identical(other.id, id) || other.id == id)&&(identical(other.date, date) || other.date == date)&&(identical(other.batchId, batchId) || other.batchId == batchId)&&(identical(other.batchCode, batchCode) || other.batchCode == batchCode)&&(identical(other.modelName, modelName) || other.modelName == modelName)&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.stageName, stageName) || other.stageName == stageName)&&(identical(other.qty, qty) || other.qty == qty)&&(identical(other.rateUzs, rateUzs) || other.rateUzs == rateUzs)&&(identical(other.amountUzs, amountUzs) || other.amountUzs == amountUzs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,date,batchId,batchCode,modelName,stage,stageName,qty,rateUzs,amountUzs);
}

@override
String toString() {
    return 'WorkLine(id: $id, date: $date, batchId: $batchId, batchCode: $batchCode, modelName: $modelName, stage: $stage, stageName: $stageName, qty: $qty, rateUzs: $rateUzs, amountUzs: $amountUzs)';
}


}

/// @nodoc
abstract mixin class _$WorkLineCopyWith<$Res> implements $WorkLineCopyWith<$Res> {
  factory _$WorkLineCopyWith(_WorkLine value, $Res Function(_WorkLine) _then) = __$WorkLineCopyWithImpl;
@override @useResult
$Res call({
 int id, String date, int batchId, String batchCode, String? modelName, String stage, String stageName, int qty, int rateUzs, int amountUzs
});




}
/// @nodoc
class __$WorkLineCopyWithImpl<$Res>
    implements _$WorkLineCopyWith<$Res> {
  __$WorkLineCopyWithImpl(this._self, this._then);

  final _WorkLine _self;
  final $Res Function(_WorkLine) _then;

/// Create a copy of WorkLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? date = null,Object? batchId = null,Object? batchCode = null,Object? modelName = freezed,Object? stage = null,Object? stageName = null,Object? qty = null,Object? rateUzs = null,Object? amountUzs = null,}) {
  return _then(_WorkLine(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,batchId: null == batchId ? _self.batchId : batchId // ignore: cast_nullable_to_non_nullable
as int,batchCode: null == batchCode ? _self.batchCode : batchCode // ignore: cast_nullable_to_non_nullable
as String,modelName: freezed == modelName ? _self.modelName : modelName // ignore: cast_nullable_to_non_nullable
as String?,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as String,stageName: null == stageName ? _self.stageName : stageName // ignore: cast_nullable_to_non_nullable
as String,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,rateUzs: null == rateUzs ? _self.rateUzs : rateUzs // ignore: cast_nullable_to_non_nullable
as int,amountUzs: null == amountUzs ? _self.amountUzs : amountUzs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Advance {

 int get id; int get workerId; String? get workerName; int get amountUzs; String get date; String? get note; int? get balanceUzs; String? get warning;
/// Create a copy of Advance
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdvanceCopyWith<Advance> get copyWith => _$AdvanceCopyWithImpl<Advance>(this as Advance, _$identity);

  /// Serializes this Advance to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Advance;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Advance&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.workerId, _this.workerId) || other.workerId == _this.workerId)&&(identical(other.workerName, _this.workerName) || other.workerName == _this.workerName)&&(identical(other.amountUzs, _this.amountUzs) || other.amountUzs == _this.amountUzs)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.balanceUzs, _this.balanceUzs) || other.balanceUzs == _this.balanceUzs)&&(identical(other.warning, _this.warning) || other.warning == _this.warning));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Advance;
  return Object.hash(runtimeType,_this.id,_this.workerId,_this.workerName,_this.amountUzs,_this.date,_this.note,_this.balanceUzs,_this.warning);
}

@override
String toString() {
  final _this = this as Advance;
  return 'Advance(id: ${_this.id}, workerId: ${_this.workerId}, workerName: ${_this.workerName}, amountUzs: ${_this.amountUzs}, date: ${_this.date}, note: ${_this.note}, balanceUzs: ${_this.balanceUzs}, warning: ${_this.warning})';
}


}

/// @nodoc
abstract mixin class $AdvanceCopyWith<$Res>  {
  factory $AdvanceCopyWith(Advance value, $Res Function(Advance) _then) = _$AdvanceCopyWithImpl;
@useResult
$Res call({
 int id, int workerId, String? workerName, int amountUzs, String date, String? note, int? balanceUzs, String? warning
});




}
/// @nodoc
class _$AdvanceCopyWithImpl<$Res>
    implements $AdvanceCopyWith<$Res> {
  _$AdvanceCopyWithImpl(this._self, this._then);

  final Advance _self;
  final $Res Function(Advance) _then;

/// Create a copy of Advance
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? workerId = null,Object? workerName = freezed,Object? amountUzs = null,Object? date = null,Object? note = freezed,Object? balanceUzs = freezed,Object? warning = freezed,}) {
  return _then(Advance(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,workerId: null == workerId ? _self.workerId : workerId // ignore: cast_nullable_to_non_nullable
as int,workerName: freezed == workerName ? _self.workerName : workerName // ignore: cast_nullable_to_non_nullable
as String?,amountUzs: null == amountUzs ? _self.amountUzs : amountUzs // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,balanceUzs: freezed == balanceUzs ? _self.balanceUzs : balanceUzs // ignore: cast_nullable_to_non_nullable
as int?,warning: freezed == warning ? _self.warning : warning // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Advance].
extension AdvancePatterns on Advance {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Advance value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Advance() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Advance value)  $default,){
final _that = this;
switch (_that) {
case _Advance():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Advance value)?  $default,){
final _that = this;
switch (_that) {
case _Advance() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int workerId,  String? workerName,  int amountUzs,  String date,  String? note,  int? balanceUzs,  String? warning)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Advance() when $default != null:
return $default(_that.id,_that.workerId,_that.workerName,_that.amountUzs,_that.date,_that.note,_that.balanceUzs,_that.warning);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int workerId,  String? workerName,  int amountUzs,  String date,  String? note,  int? balanceUzs,  String? warning)  $default,) {final _that = this;
switch (_that) {
case _Advance():
return $default(_that.id,_that.workerId,_that.workerName,_that.amountUzs,_that.date,_that.note,_that.balanceUzs,_that.warning);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int workerId,  String? workerName,  int amountUzs,  String date,  String? note,  int? balanceUzs,  String? warning)?  $default,) {final _that = this;
switch (_that) {
case _Advance() when $default != null:
return $default(_that.id,_that.workerId,_that.workerName,_that.amountUzs,_that.date,_that.note,_that.balanceUzs,_that.warning);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Advance implements Advance {
  const _Advance({required this.id, required this.workerId, this.workerName, required this.amountUzs, required this.date, this.note, this.balanceUzs, this.warning});
  factory _Advance.fromJson(Map<String, dynamic> json) => _$AdvanceFromJson(json);

@override final  int id;
@override final  int workerId;
@override final  String? workerName;
@override final  int amountUzs;
@override final  String date;
@override final  String? note;
@override final  int? balanceUzs;
@override final  String? warning;

/// Create a copy of Advance
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdvanceCopyWith<_Advance> get copyWith => __$AdvanceCopyWithImpl<_Advance>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdvanceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Advance&&(identical(other.id, id) || other.id == id)&&(identical(other.workerId, workerId) || other.workerId == workerId)&&(identical(other.workerName, workerName) || other.workerName == workerName)&&(identical(other.amountUzs, amountUzs) || other.amountUzs == amountUzs)&&(identical(other.date, date) || other.date == date)&&(identical(other.note, note) || other.note == note)&&(identical(other.balanceUzs, balanceUzs) || other.balanceUzs == balanceUzs)&&(identical(other.warning, warning) || other.warning == warning));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,workerId,workerName,amountUzs,date,note,balanceUzs,warning);
}

@override
String toString() {
    return 'Advance(id: $id, workerId: $workerId, workerName: $workerName, amountUzs: $amountUzs, date: $date, note: $note, balanceUzs: $balanceUzs, warning: $warning)';
}


}

/// @nodoc
abstract mixin class _$AdvanceCopyWith<$Res> implements $AdvanceCopyWith<$Res> {
  factory _$AdvanceCopyWith(_Advance value, $Res Function(_Advance) _then) = __$AdvanceCopyWithImpl;
@override @useResult
$Res call({
 int id, int workerId, String? workerName, int amountUzs, String date, String? note, int? balanceUzs, String? warning
});




}
/// @nodoc
class __$AdvanceCopyWithImpl<$Res>
    implements _$AdvanceCopyWith<$Res> {
  __$AdvanceCopyWithImpl(this._self, this._then);

  final _Advance _self;
  final $Res Function(_Advance) _then;

/// Create a copy of Advance
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? workerId = null,Object? workerName = freezed,Object? amountUzs = null,Object? date = null,Object? note = freezed,Object? balanceUzs = freezed,Object? warning = freezed,}) {
  return _then(_Advance(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,workerId: null == workerId ? _self.workerId : workerId // ignore: cast_nullable_to_non_nullable
as int,workerName: freezed == workerName ? _self.workerName : workerName // ignore: cast_nullable_to_non_nullable
as String?,amountUzs: null == amountUzs ? _self.amountUzs : amountUzs // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,balanceUzs: freezed == balanceUzs ? _self.balanceUzs : balanceUzs // ignore: cast_nullable_to_non_nullable
as int?,warning: freezed == warning ? _self.warning : warning // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SalaryPayment {

 int get id; int get workerId; String? get workerName; String get period; int get amountUzs; String get date; String? get note; int? get balanceUzs; String? get warning;
/// Create a copy of SalaryPayment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SalaryPaymentCopyWith<SalaryPayment> get copyWith => _$SalaryPaymentCopyWithImpl<SalaryPayment>(this as SalaryPayment, _$identity);

  /// Serializes this SalaryPayment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SalaryPayment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SalaryPayment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.workerId, _this.workerId) || other.workerId == _this.workerId)&&(identical(other.workerName, _this.workerName) || other.workerName == _this.workerName)&&(identical(other.period, _this.period) || other.period == _this.period)&&(identical(other.amountUzs, _this.amountUzs) || other.amountUzs == _this.amountUzs)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.balanceUzs, _this.balanceUzs) || other.balanceUzs == _this.balanceUzs)&&(identical(other.warning, _this.warning) || other.warning == _this.warning));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SalaryPayment;
  return Object.hash(runtimeType,_this.id,_this.workerId,_this.workerName,_this.period,_this.amountUzs,_this.date,_this.note,_this.balanceUzs,_this.warning);
}

@override
String toString() {
  final _this = this as SalaryPayment;
  return 'SalaryPayment(id: ${_this.id}, workerId: ${_this.workerId}, workerName: ${_this.workerName}, period: ${_this.period}, amountUzs: ${_this.amountUzs}, date: ${_this.date}, note: ${_this.note}, balanceUzs: ${_this.balanceUzs}, warning: ${_this.warning})';
}


}

/// @nodoc
abstract mixin class $SalaryPaymentCopyWith<$Res>  {
  factory $SalaryPaymentCopyWith(SalaryPayment value, $Res Function(SalaryPayment) _then) = _$SalaryPaymentCopyWithImpl;
@useResult
$Res call({
 int id, int workerId, String? workerName, String period, int amountUzs, String date, String? note, int? balanceUzs, String? warning
});




}
/// @nodoc
class _$SalaryPaymentCopyWithImpl<$Res>
    implements $SalaryPaymentCopyWith<$Res> {
  _$SalaryPaymentCopyWithImpl(this._self, this._then);

  final SalaryPayment _self;
  final $Res Function(SalaryPayment) _then;

/// Create a copy of SalaryPayment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? workerId = null,Object? workerName = freezed,Object? period = null,Object? amountUzs = null,Object? date = null,Object? note = freezed,Object? balanceUzs = freezed,Object? warning = freezed,}) {
  return _then(SalaryPayment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,workerId: null == workerId ? _self.workerId : workerId // ignore: cast_nullable_to_non_nullable
as int,workerName: freezed == workerName ? _self.workerName : workerName // ignore: cast_nullable_to_non_nullable
as String?,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as String,amountUzs: null == amountUzs ? _self.amountUzs : amountUzs // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,balanceUzs: freezed == balanceUzs ? _self.balanceUzs : balanceUzs // ignore: cast_nullable_to_non_nullable
as int?,warning: freezed == warning ? _self.warning : warning // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SalaryPayment].
extension SalaryPaymentPatterns on SalaryPayment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SalaryPayment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SalaryPayment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SalaryPayment value)  $default,){
final _that = this;
switch (_that) {
case _SalaryPayment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SalaryPayment value)?  $default,){
final _that = this;
switch (_that) {
case _SalaryPayment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int workerId,  String? workerName,  String period,  int amountUzs,  String date,  String? note,  int? balanceUzs,  String? warning)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SalaryPayment() when $default != null:
return $default(_that.id,_that.workerId,_that.workerName,_that.period,_that.amountUzs,_that.date,_that.note,_that.balanceUzs,_that.warning);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int workerId,  String? workerName,  String period,  int amountUzs,  String date,  String? note,  int? balanceUzs,  String? warning)  $default,) {final _that = this;
switch (_that) {
case _SalaryPayment():
return $default(_that.id,_that.workerId,_that.workerName,_that.period,_that.amountUzs,_that.date,_that.note,_that.balanceUzs,_that.warning);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int workerId,  String? workerName,  String period,  int amountUzs,  String date,  String? note,  int? balanceUzs,  String? warning)?  $default,) {final _that = this;
switch (_that) {
case _SalaryPayment() when $default != null:
return $default(_that.id,_that.workerId,_that.workerName,_that.period,_that.amountUzs,_that.date,_that.note,_that.balanceUzs,_that.warning);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SalaryPayment implements SalaryPayment {
  const _SalaryPayment({required this.id, required this.workerId, this.workerName, required this.period, required this.amountUzs, required this.date, this.note, this.balanceUzs, this.warning});
  factory _SalaryPayment.fromJson(Map<String, dynamic> json) => _$SalaryPaymentFromJson(json);

@override final  int id;
@override final  int workerId;
@override final  String? workerName;
@override final  String period;
@override final  int amountUzs;
@override final  String date;
@override final  String? note;
@override final  int? balanceUzs;
@override final  String? warning;

/// Create a copy of SalaryPayment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SalaryPaymentCopyWith<_SalaryPayment> get copyWith => __$SalaryPaymentCopyWithImpl<_SalaryPayment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SalaryPaymentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SalaryPayment&&(identical(other.id, id) || other.id == id)&&(identical(other.workerId, workerId) || other.workerId == workerId)&&(identical(other.workerName, workerName) || other.workerName == workerName)&&(identical(other.period, period) || other.period == period)&&(identical(other.amountUzs, amountUzs) || other.amountUzs == amountUzs)&&(identical(other.date, date) || other.date == date)&&(identical(other.note, note) || other.note == note)&&(identical(other.balanceUzs, balanceUzs) || other.balanceUzs == balanceUzs)&&(identical(other.warning, warning) || other.warning == warning));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,workerId,workerName,period,amountUzs,date,note,balanceUzs,warning);
}

@override
String toString() {
    return 'SalaryPayment(id: $id, workerId: $workerId, workerName: $workerName, period: $period, amountUzs: $amountUzs, date: $date, note: $note, balanceUzs: $balanceUzs, warning: $warning)';
}


}

/// @nodoc
abstract mixin class _$SalaryPaymentCopyWith<$Res> implements $SalaryPaymentCopyWith<$Res> {
  factory _$SalaryPaymentCopyWith(_SalaryPayment value, $Res Function(_SalaryPayment) _then) = __$SalaryPaymentCopyWithImpl;
@override @useResult
$Res call({
 int id, int workerId, String? workerName, String period, int amountUzs, String date, String? note, int? balanceUzs, String? warning
});




}
/// @nodoc
class __$SalaryPaymentCopyWithImpl<$Res>
    implements _$SalaryPaymentCopyWith<$Res> {
  __$SalaryPaymentCopyWithImpl(this._self, this._then);

  final _SalaryPayment _self;
  final $Res Function(_SalaryPayment) _then;

/// Create a copy of SalaryPayment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? workerId = null,Object? workerName = freezed,Object? period = null,Object? amountUzs = null,Object? date = null,Object? note = freezed,Object? balanceUzs = freezed,Object? warning = freezed,}) {
  return _then(_SalaryPayment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,workerId: null == workerId ? _self.workerId : workerId // ignore: cast_nullable_to_non_nullable
as int,workerName: freezed == workerName ? _self.workerName : workerName // ignore: cast_nullable_to_non_nullable
as String?,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as String,amountUzs: null == amountUzs ? _self.amountUzs : amountUzs // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,balanceUzs: freezed == balanceUzs ? _self.balanceUzs : balanceUzs // ignore: cast_nullable_to_non_nullable
as int?,warning: freezed == warning ? _self.warning : warning // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$WorkerPayroll {

 String get month; PayrollRow get summary; List<WorkLine> get works; List<Advance> get advances; List<SalaryPayment> get payments;
/// Create a copy of WorkerPayroll
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkerPayrollCopyWith<WorkerPayroll> get copyWith => _$WorkerPayrollCopyWithImpl<WorkerPayroll>(this as WorkerPayroll, _$identity);

  /// Serializes this WorkerPayroll to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WorkerPayroll;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkerPayroll&&(identical(other.month, _this.month) || other.month == _this.month)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&const DeepCollectionEquality().equals(other.works, _this.works)&&const DeepCollectionEquality().equals(other.advances, _this.advances)&&const DeepCollectionEquality().equals(other.payments, _this.payments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WorkerPayroll;
  return Object.hash(runtimeType,_this.month,_this.summary,const DeepCollectionEquality().hash(_this.works),const DeepCollectionEquality().hash(_this.advances),const DeepCollectionEquality().hash(_this.payments));
}

@override
String toString() {
  final _this = this as WorkerPayroll;
  return 'WorkerPayroll(month: ${_this.month}, summary: ${_this.summary}, works: ${_this.works}, advances: ${_this.advances}, payments: ${_this.payments})';
}


}

/// @nodoc
abstract mixin class $WorkerPayrollCopyWith<$Res>  {
  factory $WorkerPayrollCopyWith(WorkerPayroll value, $Res Function(WorkerPayroll) _then) = _$WorkerPayrollCopyWithImpl;
@useResult
$Res call({
 String month, PayrollRow summary, List<WorkLine> works, List<Advance> advances, List<SalaryPayment> payments
});


$PayrollRowCopyWith<$Res> get summary;

}
/// @nodoc
class _$WorkerPayrollCopyWithImpl<$Res>
    implements $WorkerPayrollCopyWith<$Res> {
  _$WorkerPayrollCopyWithImpl(this._self, this._then);

  final WorkerPayroll _self;
  final $Res Function(WorkerPayroll) _then;

/// Create a copy of WorkerPayroll
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? month = null,Object? summary = null,Object? works = null,Object? advances = null,Object? payments = null,}) {
  return _then(WorkerPayroll(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as PayrollRow,works: null == works ? _self.works : works // ignore: cast_nullable_to_non_nullable
as List<WorkLine>,advances: null == advances ? _self.advances : advances // ignore: cast_nullable_to_non_nullable
as List<Advance>,payments: null == payments ? _self.payments : payments // ignore: cast_nullable_to_non_nullable
as List<SalaryPayment>,
  ));
}
/// Create a copy of WorkerPayroll
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PayrollRowCopyWith<$Res> get summary {
  
  return $PayrollRowCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// Adds pattern-matching-related methods to [WorkerPayroll].
extension WorkerPayrollPatterns on WorkerPayroll {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkerPayroll value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkerPayroll() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkerPayroll value)  $default,){
final _that = this;
switch (_that) {
case _WorkerPayroll():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkerPayroll value)?  $default,){
final _that = this;
switch (_that) {
case _WorkerPayroll() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String month,  PayrollRow summary,  List<WorkLine> works,  List<Advance> advances,  List<SalaryPayment> payments)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkerPayroll() when $default != null:
return $default(_that.month,_that.summary,_that.works,_that.advances,_that.payments);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String month,  PayrollRow summary,  List<WorkLine> works,  List<Advance> advances,  List<SalaryPayment> payments)  $default,) {final _that = this;
switch (_that) {
case _WorkerPayroll():
return $default(_that.month,_that.summary,_that.works,_that.advances,_that.payments);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String month,  PayrollRow summary,  List<WorkLine> works,  List<Advance> advances,  List<SalaryPayment> payments)?  $default,) {final _that = this;
switch (_that) {
case _WorkerPayroll() when $default != null:
return $default(_that.month,_that.summary,_that.works,_that.advances,_that.payments);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorkerPayroll implements WorkerPayroll {
  const _WorkerPayroll({required this.month, required this.summary,  List<WorkLine> works = const [],  List<Advance> advances = const [],  List<SalaryPayment> payments = const []}): _works = works,_advances = advances,_payments = payments;
  factory _WorkerPayroll.fromJson(Map<String, dynamic> json) => _$WorkerPayrollFromJson(json);

@override final  String month;
@override final  PayrollRow summary;
 final  List<WorkLine> _works;
@override@JsonKey() List<WorkLine> get works {
  if (_works is EqualUnmodifiableListView) return _works;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_works);
}

 final  List<Advance> _advances;
@override@JsonKey() List<Advance> get advances {
  if (_advances is EqualUnmodifiableListView) return _advances;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_advances);
}

 final  List<SalaryPayment> _payments;
@override@JsonKey() List<SalaryPayment> get payments {
  if (_payments is EqualUnmodifiableListView) return _payments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_payments);
}


/// Create a copy of WorkerPayroll
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkerPayrollCopyWith<_WorkerPayroll> get copyWith => __$WorkerPayrollCopyWithImpl<_WorkerPayroll>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkerPayrollToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkerPayroll&&(identical(other.month, month) || other.month == month)&&(identical(other.summary, summary) || other.summary == summary)&&const DeepCollectionEquality().equals(other.works, _works)&&const DeepCollectionEquality().equals(other.advances, _advances)&&const DeepCollectionEquality().equals(other.payments, _payments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,month,summary,const DeepCollectionEquality().hash(_works),const DeepCollectionEquality().hash(_advances),const DeepCollectionEquality().hash(_payments));
}

@override
String toString() {
    return 'WorkerPayroll(month: $month, summary: $summary, works: $works, advances: $advances, payments: $payments)';
}


}

/// @nodoc
abstract mixin class _$WorkerPayrollCopyWith<$Res> implements $WorkerPayrollCopyWith<$Res> {
  factory _$WorkerPayrollCopyWith(_WorkerPayroll value, $Res Function(_WorkerPayroll) _then) = __$WorkerPayrollCopyWithImpl;
@override @useResult
$Res call({
 String month, PayrollRow summary, List<WorkLine> works, List<Advance> advances, List<SalaryPayment> payments
});


@override $PayrollRowCopyWith<$Res> get summary;

}
/// @nodoc
class __$WorkerPayrollCopyWithImpl<$Res>
    implements _$WorkerPayrollCopyWith<$Res> {
  __$WorkerPayrollCopyWithImpl(this._self, this._then);

  final _WorkerPayroll _self;
  final $Res Function(_WorkerPayroll) _then;

/// Create a copy of WorkerPayroll
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? month = null,Object? summary = null,Object? works = null,Object? advances = null,Object? payments = null,}) {
  return _then(_WorkerPayroll(
month: null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as PayrollRow,works: null == works ? _self._works : works // ignore: cast_nullable_to_non_nullable
as List<WorkLine>,advances: null == advances ? _self._advances : advances // ignore: cast_nullable_to_non_nullable
as List<Advance>,payments: null == payments ? _self._payments : payments // ignore: cast_nullable_to_non_nullable
as List<SalaryPayment>,
  ));
}

/// Create a copy of WorkerPayroll
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PayrollRowCopyWith<$Res> get summary {
  
  return $PayrollRowCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}

// dart format on
