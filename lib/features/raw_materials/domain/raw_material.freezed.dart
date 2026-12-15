// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'raw_material.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RawMaterial {

 int get id; int get filialId; String get name; String? get color; String get weightKg; String get remainingKg; String get usedKg; String get pricePerKg; String get currency; String? get rate; bool get rateIsFallback; int get totalUzs; String get date; String? get note;
/// Create a copy of RawMaterial
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RawMaterialCopyWith<RawMaterial> get copyWith => _$RawMaterialCopyWithImpl<RawMaterial>(this as RawMaterial, _$identity);

  /// Serializes this RawMaterial to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RawMaterial;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RawMaterial&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.filialId, _this.filialId) || other.filialId == _this.filialId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.weightKg, _this.weightKg) || other.weightKg == _this.weightKg)&&(identical(other.remainingKg, _this.remainingKg) || other.remainingKg == _this.remainingKg)&&(identical(other.usedKg, _this.usedKg) || other.usedKg == _this.usedKg)&&(identical(other.pricePerKg, _this.pricePerKg) || other.pricePerKg == _this.pricePerKg)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.rate, _this.rate) || other.rate == _this.rate)&&(identical(other.rateIsFallback, _this.rateIsFallback) || other.rateIsFallback == _this.rateIsFallback)&&(identical(other.totalUzs, _this.totalUzs) || other.totalUzs == _this.totalUzs)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.note, _this.note) || other.note == _this.note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RawMaterial;
  return Object.hash(runtimeType,_this.id,_this.filialId,_this.name,_this.color,_this.weightKg,_this.remainingKg,_this.usedKg,_this.pricePerKg,_this.currency,_this.rate,_this.rateIsFallback,_this.totalUzs,_this.date,_this.note);
}

@override
String toString() {
  final _this = this as RawMaterial;
  return 'RawMaterial(id: ${_this.id}, filialId: ${_this.filialId}, name: ${_this.name}, color: ${_this.color}, weightKg: ${_this.weightKg}, remainingKg: ${_this.remainingKg}, usedKg: ${_this.usedKg}, pricePerKg: ${_this.pricePerKg}, currency: ${_this.currency}, rate: ${_this.rate}, rateIsFallback: ${_this.rateIsFallback}, totalUzs: ${_this.totalUzs}, date: ${_this.date}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $RawMaterialCopyWith<$Res>  {
  factory $RawMaterialCopyWith(RawMaterial value, $Res Function(RawMaterial) _then) = _$RawMaterialCopyWithImpl;
@useResult
$Res call({
 int id, int filialId, String name, String? color, String weightKg, String remainingKg, String usedKg, String pricePerKg, String currency, String? rate, bool rateIsFallback, int totalUzs, String date, String? note
});




}
/// @nodoc
class _$RawMaterialCopyWithImpl<$Res>
    implements $RawMaterialCopyWith<$Res> {
  _$RawMaterialCopyWithImpl(this._self, this._then);

  final RawMaterial _self;
  final $Res Function(RawMaterial) _then;

/// Create a copy of RawMaterial
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? filialId = null,Object? name = null,Object? color = freezed,Object? weightKg = null,Object? remainingKg = null,Object? usedKg = null,Object? pricePerKg = null,Object? currency = null,Object? rate = freezed,Object? rateIsFallback = null,Object? totalUzs = null,Object? date = null,Object? note = freezed,}) {
  return _then(RawMaterial(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,filialId: null == filialId ? _self.filialId : filialId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,weightKg: null == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as String,remainingKg: null == remainingKg ? _self.remainingKg : remainingKg // ignore: cast_nullable_to_non_nullable
as String,usedKg: null == usedKg ? _self.usedKg : usedKg // ignore: cast_nullable_to_non_nullable
as String,pricePerKg: null == pricePerKg ? _self.pricePerKg : pricePerKg // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,rate: freezed == rate ? _self.rate : rate // ignore: cast_nullable_to_non_nullable
as String?,rateIsFallback: null == rateIsFallback ? _self.rateIsFallback : rateIsFallback // ignore: cast_nullable_to_non_nullable
as bool,totalUzs: null == totalUzs ? _self.totalUzs : totalUzs // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RawMaterial].
extension RawMaterialPatterns on RawMaterial {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RawMaterial value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RawMaterial() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RawMaterial value)  $default,){
final _that = this;
switch (_that) {
case _RawMaterial():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RawMaterial value)?  $default,){
final _that = this;
switch (_that) {
case _RawMaterial() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int filialId,  String name,  String? color,  String weightKg,  String remainingKg,  String usedKg,  String pricePerKg,  String currency,  String? rate,  bool rateIsFallback,  int totalUzs,  String date,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RawMaterial() when $default != null:
return $default(_that.id,_that.filialId,_that.name,_that.color,_that.weightKg,_that.remainingKg,_that.usedKg,_that.pricePerKg,_that.currency,_that.rate,_that.rateIsFallback,_that.totalUzs,_that.date,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int filialId,  String name,  String? color,  String weightKg,  String remainingKg,  String usedKg,  String pricePerKg,  String currency,  String? rate,  bool rateIsFallback,  int totalUzs,  String date,  String? note)  $default,) {final _that = this;
switch (_that) {
case _RawMaterial():
return $default(_that.id,_that.filialId,_that.name,_that.color,_that.weightKg,_that.remainingKg,_that.usedKg,_that.pricePerKg,_that.currency,_that.rate,_that.rateIsFallback,_that.totalUzs,_that.date,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int filialId,  String name,  String? color,  String weightKg,  String remainingKg,  String usedKg,  String pricePerKg,  String currency,  String? rate,  bool rateIsFallback,  int totalUzs,  String date,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _RawMaterial() when $default != null:
return $default(_that.id,_that.filialId,_that.name,_that.color,_that.weightKg,_that.remainingKg,_that.usedKg,_that.pricePerKg,_that.currency,_that.rate,_that.rateIsFallback,_that.totalUzs,_that.date,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RawMaterial implements RawMaterial {
  const _RawMaterial({required this.id, required this.filialId, required this.name, this.color, required this.weightKg, required this.remainingKg, this.usedKg = '0.000', required this.pricePerKg, required this.currency, this.rate, this.rateIsFallback = false, required this.totalUzs, required this.date, this.note});
  factory _RawMaterial.fromJson(Map<String, dynamic> json) => _$RawMaterialFromJson(json);

@override final  int id;
@override final  int filialId;
@override final  String name;
@override final  String? color;
@override final  String weightKg;
@override final  String remainingKg;
@override@JsonKey() final  String usedKg;
@override final  String pricePerKg;
@override final  String currency;
@override final  String? rate;
@override@JsonKey() final  bool rateIsFallback;
@override final  int totalUzs;
@override final  String date;
@override final  String? note;

/// Create a copy of RawMaterial
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RawMaterialCopyWith<_RawMaterial> get copyWith => __$RawMaterialCopyWithImpl<_RawMaterial>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RawMaterialToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RawMaterial&&(identical(other.id, id) || other.id == id)&&(identical(other.filialId, filialId) || other.filialId == filialId)&&(identical(other.name, name) || other.name == name)&&(identical(other.color, color) || other.color == color)&&(identical(other.weightKg, weightKg) || other.weightKg == weightKg)&&(identical(other.remainingKg, remainingKg) || other.remainingKg == remainingKg)&&(identical(other.usedKg, usedKg) || other.usedKg == usedKg)&&(identical(other.pricePerKg, pricePerKg) || other.pricePerKg == pricePerKg)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.rate, rate) || other.rate == rate)&&(identical(other.rateIsFallback, rateIsFallback) || other.rateIsFallback == rateIsFallback)&&(identical(other.totalUzs, totalUzs) || other.totalUzs == totalUzs)&&(identical(other.date, date) || other.date == date)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,filialId,name,color,weightKg,remainingKg,usedKg,pricePerKg,currency,rate,rateIsFallback,totalUzs,date,note);
}

@override
String toString() {
    return 'RawMaterial(id: $id, filialId: $filialId, name: $name, color: $color, weightKg: $weightKg, remainingKg: $remainingKg, usedKg: $usedKg, pricePerKg: $pricePerKg, currency: $currency, rate: $rate, rateIsFallback: $rateIsFallback, totalUzs: $totalUzs, date: $date, note: $note)';
}


}

/// @nodoc
abstract mixin class _$RawMaterialCopyWith<$Res> implements $RawMaterialCopyWith<$Res> {
  factory _$RawMaterialCopyWith(_RawMaterial value, $Res Function(_RawMaterial) _then) = __$RawMaterialCopyWithImpl;
@override @useResult
$Res call({
 int id, int filialId, String name, String? color, String weightKg, String remainingKg, String usedKg, String pricePerKg, String currency, String? rate, bool rateIsFallback, int totalUzs, String date, String? note
});




}
/// @nodoc
class __$RawMaterialCopyWithImpl<$Res>
    implements _$RawMaterialCopyWith<$Res> {
  __$RawMaterialCopyWithImpl(this._self, this._then);

  final _RawMaterial _self;
  final $Res Function(_RawMaterial) _then;

/// Create a copy of RawMaterial
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? filialId = null,Object? name = null,Object? color = freezed,Object? weightKg = null,Object? remainingKg = null,Object? usedKg = null,Object? pricePerKg = null,Object? currency = null,Object? rate = freezed,Object? rateIsFallback = null,Object? totalUzs = null,Object? date = null,Object? note = freezed,}) {
  return _then(_RawMaterial(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,filialId: null == filialId ? _self.filialId : filialId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,weightKg: null == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as String,remainingKg: null == remainingKg ? _self.remainingKg : remainingKg // ignore: cast_nullable_to_non_nullable
as String,usedKg: null == usedKg ? _self.usedKg : usedKg // ignore: cast_nullable_to_non_nullable
as String,pricePerKg: null == pricePerKg ? _self.pricePerKg : pricePerKg // ignore: cast_nullable_to_non_nullable
as String,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,rate: freezed == rate ? _self.rate : rate // ignore: cast_nullable_to_non_nullable
as String?,rateIsFallback: null == rateIsFallback ? _self.rateIsFallback : rateIsFallback // ignore: cast_nullable_to_non_nullable
as bool,totalUzs: null == totalUzs ? _self.totalUzs : totalUzs // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$CurrencyRate {

 String get date; String get usdUzs; String get rateDate; bool get isFallback;
/// Create a copy of CurrencyRate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CurrencyRateCopyWith<CurrencyRate> get copyWith => _$CurrencyRateCopyWithImpl<CurrencyRate>(this as CurrencyRate, _$identity);

  /// Serializes this CurrencyRate to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CurrencyRate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CurrencyRate&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.usdUzs, _this.usdUzs) || other.usdUzs == _this.usdUzs)&&(identical(other.rateDate, _this.rateDate) || other.rateDate == _this.rateDate)&&(identical(other.isFallback, _this.isFallback) || other.isFallback == _this.isFallback));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CurrencyRate;
  return Object.hash(runtimeType,_this.date,_this.usdUzs,_this.rateDate,_this.isFallback);
}

@override
String toString() {
  final _this = this as CurrencyRate;
  return 'CurrencyRate(date: ${_this.date}, usdUzs: ${_this.usdUzs}, rateDate: ${_this.rateDate}, isFallback: ${_this.isFallback})';
}


}

/// @nodoc
abstract mixin class $CurrencyRateCopyWith<$Res>  {
  factory $CurrencyRateCopyWith(CurrencyRate value, $Res Function(CurrencyRate) _then) = _$CurrencyRateCopyWithImpl;
@useResult
$Res call({
 String date, String usdUzs, String rateDate, bool isFallback
});




}
/// @nodoc
class _$CurrencyRateCopyWithImpl<$Res>
    implements $CurrencyRateCopyWith<$Res> {
  _$CurrencyRateCopyWithImpl(this._self, this._then);

  final CurrencyRate _self;
  final $Res Function(CurrencyRate) _then;

/// Create a copy of CurrencyRate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? usdUzs = null,Object? rateDate = null,Object? isFallback = null,}) {
  return _then(CurrencyRate(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,usdUzs: null == usdUzs ? _self.usdUzs : usdUzs // ignore: cast_nullable_to_non_nullable
as String,rateDate: null == rateDate ? _self.rateDate : rateDate // ignore: cast_nullable_to_non_nullable
as String,isFallback: null == isFallback ? _self.isFallback : isFallback // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CurrencyRate].
extension CurrencyRatePatterns on CurrencyRate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CurrencyRate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CurrencyRate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CurrencyRate value)  $default,){
final _that = this;
switch (_that) {
case _CurrencyRate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CurrencyRate value)?  $default,){
final _that = this;
switch (_that) {
case _CurrencyRate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String date,  String usdUzs,  String rateDate,  bool isFallback)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CurrencyRate() when $default != null:
return $default(_that.date,_that.usdUzs,_that.rateDate,_that.isFallback);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String date,  String usdUzs,  String rateDate,  bool isFallback)  $default,) {final _that = this;
switch (_that) {
case _CurrencyRate():
return $default(_that.date,_that.usdUzs,_that.rateDate,_that.isFallback);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String date,  String usdUzs,  String rateDate,  bool isFallback)?  $default,) {final _that = this;
switch (_that) {
case _CurrencyRate() when $default != null:
return $default(_that.date,_that.usdUzs,_that.rateDate,_that.isFallback);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CurrencyRate implements CurrencyRate {
  const _CurrencyRate({required this.date, required this.usdUzs, required this.rateDate, this.isFallback = false});
  factory _CurrencyRate.fromJson(Map<String, dynamic> json) => _$CurrencyRateFromJson(json);

@override final  String date;
@override final  String usdUzs;
@override final  String rateDate;
@override@JsonKey() final  bool isFallback;

/// Create a copy of CurrencyRate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CurrencyRateCopyWith<_CurrencyRate> get copyWith => __$CurrencyRateCopyWithImpl<_CurrencyRate>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CurrencyRateToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CurrencyRate&&(identical(other.date, date) || other.date == date)&&(identical(other.usdUzs, usdUzs) || other.usdUzs == usdUzs)&&(identical(other.rateDate, rateDate) || other.rateDate == rateDate)&&(identical(other.isFallback, isFallback) || other.isFallback == isFallback));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,usdUzs,rateDate,isFallback);
}

@override
String toString() {
    return 'CurrencyRate(date: $date, usdUzs: $usdUzs, rateDate: $rateDate, isFallback: $isFallback)';
}


}

/// @nodoc
abstract mixin class _$CurrencyRateCopyWith<$Res> implements $CurrencyRateCopyWith<$Res> {
  factory _$CurrencyRateCopyWith(_CurrencyRate value, $Res Function(_CurrencyRate) _then) = __$CurrencyRateCopyWithImpl;
@override @useResult
$Res call({
 String date, String usdUzs, String rateDate, bool isFallback
});




}
/// @nodoc
class __$CurrencyRateCopyWithImpl<$Res>
    implements _$CurrencyRateCopyWith<$Res> {
  __$CurrencyRateCopyWithImpl(this._self, this._then);

  final _CurrencyRate _self;
  final $Res Function(_CurrencyRate) _then;

/// Create a copy of CurrencyRate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? usdUzs = null,Object? rateDate = null,Object? isFallback = null,}) {
  return _then(_CurrencyRate(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,usdUzs: null == usdUzs ? _self.usdUzs : usdUzs // ignore: cast_nullable_to_non_nullable
as String,rateDate: null == rateDate ? _self.rateDate : rateDate // ignore: cast_nullable_to_non_nullable
as String,isFallback: null == isFallback ? _self.isFallback : isFallback // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
