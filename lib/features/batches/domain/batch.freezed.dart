// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'batch.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BatchMaterial {

 int get rawMaterialId; String get name; String? get color; String get kg;
/// Create a copy of BatchMaterial
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BatchMaterialCopyWith<BatchMaterial> get copyWith => _$BatchMaterialCopyWithImpl<BatchMaterial>(this as BatchMaterial, _$identity);

  /// Serializes this BatchMaterial to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BatchMaterial;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BatchMaterial&&(identical(other.rawMaterialId, _this.rawMaterialId) || other.rawMaterialId == _this.rawMaterialId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.kg, _this.kg) || other.kg == _this.kg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BatchMaterial;
  return Object.hash(runtimeType,_this.rawMaterialId,_this.name,_this.color,_this.kg);
}

@override
String toString() {
  final _this = this as BatchMaterial;
  return 'BatchMaterial(rawMaterialId: ${_this.rawMaterialId}, name: ${_this.name}, color: ${_this.color}, kg: ${_this.kg})';
}


}

/// @nodoc
abstract mixin class $BatchMaterialCopyWith<$Res>  {
  factory $BatchMaterialCopyWith(BatchMaterial value, $Res Function(BatchMaterial) _then) = _$BatchMaterialCopyWithImpl;
@useResult
$Res call({
 int rawMaterialId, String name, String? color, String kg
});




}
/// @nodoc
class _$BatchMaterialCopyWithImpl<$Res>
    implements $BatchMaterialCopyWith<$Res> {
  _$BatchMaterialCopyWithImpl(this._self, this._then);

  final BatchMaterial _self;
  final $Res Function(BatchMaterial) _then;

/// Create a copy of BatchMaterial
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rawMaterialId = null,Object? name = null,Object? color = freezed,Object? kg = null,}) {
  return _then(BatchMaterial(
rawMaterialId: null == rawMaterialId ? _self.rawMaterialId : rawMaterialId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,kg: null == kg ? _self.kg : kg // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BatchMaterial].
extension BatchMaterialPatterns on BatchMaterial {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BatchMaterial value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BatchMaterial() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BatchMaterial value)  $default,){
final _that = this;
switch (_that) {
case _BatchMaterial():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BatchMaterial value)?  $default,){
final _that = this;
switch (_that) {
case _BatchMaterial() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int rawMaterialId,  String name,  String? color,  String kg)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BatchMaterial() when $default != null:
return $default(_that.rawMaterialId,_that.name,_that.color,_that.kg);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int rawMaterialId,  String name,  String? color,  String kg)  $default,) {final _that = this;
switch (_that) {
case _BatchMaterial():
return $default(_that.rawMaterialId,_that.name,_that.color,_that.kg);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int rawMaterialId,  String name,  String? color,  String kg)?  $default,) {final _that = this;
switch (_that) {
case _BatchMaterial() when $default != null:
return $default(_that.rawMaterialId,_that.name,_that.color,_that.kg);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BatchMaterial implements BatchMaterial {
  const _BatchMaterial({required this.rawMaterialId, required this.name, this.color, required this.kg});
  factory _BatchMaterial.fromJson(Map<String, dynamic> json) => _$BatchMaterialFromJson(json);

@override final  int rawMaterialId;
@override final  String name;
@override final  String? color;
@override final  String kg;

/// Create a copy of BatchMaterial
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BatchMaterialCopyWith<_BatchMaterial> get copyWith => __$BatchMaterialCopyWithImpl<_BatchMaterial>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BatchMaterialToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BatchMaterial&&(identical(other.rawMaterialId, rawMaterialId) || other.rawMaterialId == rawMaterialId)&&(identical(other.name, name) || other.name == name)&&(identical(other.color, color) || other.color == color)&&(identical(other.kg, kg) || other.kg == kg));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,rawMaterialId,name,color,kg);
}

@override
String toString() {
    return 'BatchMaterial(rawMaterialId: $rawMaterialId, name: $name, color: $color, kg: $kg)';
}


}

/// @nodoc
abstract mixin class _$BatchMaterialCopyWith<$Res> implements $BatchMaterialCopyWith<$Res> {
  factory _$BatchMaterialCopyWith(_BatchMaterial value, $Res Function(_BatchMaterial) _then) = __$BatchMaterialCopyWithImpl;
@override @useResult
$Res call({
 int rawMaterialId, String name, String? color, String kg
});




}
/// @nodoc
class __$BatchMaterialCopyWithImpl<$Res>
    implements _$BatchMaterialCopyWith<$Res> {
  __$BatchMaterialCopyWithImpl(this._self, this._then);

  final _BatchMaterial _self;
  final $Res Function(_BatchMaterial) _then;

/// Create a copy of BatchMaterial
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rawMaterialId = null,Object? name = null,Object? color = freezed,Object? kg = null,}) {
  return _then(_BatchMaterial(
rawMaterialId: null == rawMaterialId ? _self.rawMaterialId : rawMaterialId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,kg: null == kg ? _self.kg : kg // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Batch {

 int get id; String get code; int get filialId; int? get modelId; String? get modelName; int? get cutQty; String get status; String? get note; String? get photoUrl; String? get thumbUrl; String get totalKg; List<BatchMaterial> get materials; String get createdAt; List<StageState> get stages;
/// Create a copy of Batch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BatchCopyWith<Batch> get copyWith => _$BatchCopyWithImpl<Batch>(this as Batch, _$identity);

  /// Serializes this Batch to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Batch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Batch&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.filialId, _this.filialId) || other.filialId == _this.filialId)&&(identical(other.modelId, _this.modelId) || other.modelId == _this.modelId)&&(identical(other.modelName, _this.modelName) || other.modelName == _this.modelName)&&(identical(other.cutQty, _this.cutQty) || other.cutQty == _this.cutQty)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl)&&(identical(other.thumbUrl, _this.thumbUrl) || other.thumbUrl == _this.thumbUrl)&&(identical(other.totalKg, _this.totalKg) || other.totalKg == _this.totalKg)&&const DeepCollectionEquality().equals(other.materials, _this.materials)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&const DeepCollectionEquality().equals(other.stages, _this.stages));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Batch;
  return Object.hash(runtimeType,_this.id,_this.code,_this.filialId,_this.modelId,_this.modelName,_this.cutQty,_this.status,_this.note,_this.photoUrl,_this.thumbUrl,_this.totalKg,const DeepCollectionEquality().hash(_this.materials),_this.createdAt,const DeepCollectionEquality().hash(_this.stages));
}

@override
String toString() {
  final _this = this as Batch;
  return 'Batch(id: ${_this.id}, code: ${_this.code}, filialId: ${_this.filialId}, modelId: ${_this.modelId}, modelName: ${_this.modelName}, cutQty: ${_this.cutQty}, status: ${_this.status}, note: ${_this.note}, photoUrl: ${_this.photoUrl}, thumbUrl: ${_this.thumbUrl}, totalKg: ${_this.totalKg}, materials: ${_this.materials}, createdAt: ${_this.createdAt}, stages: ${_this.stages})';
}


}

/// @nodoc
abstract mixin class $BatchCopyWith<$Res>  {
  factory $BatchCopyWith(Batch value, $Res Function(Batch) _then) = _$BatchCopyWithImpl;
@useResult
$Res call({
 int id, String code, int filialId, int? modelId, String? modelName, int? cutQty, String status, String? note, String? photoUrl, String? thumbUrl, String totalKg, List<BatchMaterial> materials, String createdAt, List<StageState> stages
});




}
/// @nodoc
class _$BatchCopyWithImpl<$Res>
    implements $BatchCopyWith<$Res> {
  _$BatchCopyWithImpl(this._self, this._then);

  final Batch _self;
  final $Res Function(Batch) _then;

/// Create a copy of Batch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? filialId = null,Object? modelId = freezed,Object? modelName = freezed,Object? cutQty = freezed,Object? status = null,Object? note = freezed,Object? photoUrl = freezed,Object? thumbUrl = freezed,Object? totalKg = null,Object? materials = null,Object? createdAt = null,Object? stages = null,}) {
  return _then(Batch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,filialId: null == filialId ? _self.filialId : filialId // ignore: cast_nullable_to_non_nullable
as int,modelId: freezed == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as int?,modelName: freezed == modelName ? _self.modelName : modelName // ignore: cast_nullable_to_non_nullable
as String?,cutQty: freezed == cutQty ? _self.cutQty : cutQty // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,thumbUrl: freezed == thumbUrl ? _self.thumbUrl : thumbUrl // ignore: cast_nullable_to_non_nullable
as String?,totalKg: null == totalKg ? _self.totalKg : totalKg // ignore: cast_nullable_to_non_nullable
as String,materials: null == materials ? _self.materials : materials // ignore: cast_nullable_to_non_nullable
as List<BatchMaterial>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,stages: null == stages ? _self.stages : stages // ignore: cast_nullable_to_non_nullable
as List<StageState>,
  ));
}

}


/// Adds pattern-matching-related methods to [Batch].
extension BatchPatterns on Batch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Batch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Batch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Batch value)  $default,){
final _that = this;
switch (_that) {
case _Batch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Batch value)?  $default,){
final _that = this;
switch (_that) {
case _Batch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String code,  int filialId,  int? modelId,  String? modelName,  int? cutQty,  String status,  String? note,  String? photoUrl,  String? thumbUrl,  String totalKg,  List<BatchMaterial> materials,  String createdAt,  List<StageState> stages)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Batch() when $default != null:
return $default(_that.id,_that.code,_that.filialId,_that.modelId,_that.modelName,_that.cutQty,_that.status,_that.note,_that.photoUrl,_that.thumbUrl,_that.totalKg,_that.materials,_that.createdAt,_that.stages);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String code,  int filialId,  int? modelId,  String? modelName,  int? cutQty,  String status,  String? note,  String? photoUrl,  String? thumbUrl,  String totalKg,  List<BatchMaterial> materials,  String createdAt,  List<StageState> stages)  $default,) {final _that = this;
switch (_that) {
case _Batch():
return $default(_that.id,_that.code,_that.filialId,_that.modelId,_that.modelName,_that.cutQty,_that.status,_that.note,_that.photoUrl,_that.thumbUrl,_that.totalKg,_that.materials,_that.createdAt,_that.stages);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String code,  int filialId,  int? modelId,  String? modelName,  int? cutQty,  String status,  String? note,  String? photoUrl,  String? thumbUrl,  String totalKg,  List<BatchMaterial> materials,  String createdAt,  List<StageState> stages)?  $default,) {final _that = this;
switch (_that) {
case _Batch() when $default != null:
return $default(_that.id,_that.code,_that.filialId,_that.modelId,_that.modelName,_that.cutQty,_that.status,_that.note,_that.photoUrl,_that.thumbUrl,_that.totalKg,_that.materials,_that.createdAt,_that.stages);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Batch implements Batch {
  const _Batch({required this.id, required this.code, required this.filialId, this.modelId, this.modelName, this.cutQty, required this.status, this.note, this.photoUrl, this.thumbUrl, this.totalKg = '0.000',  List<BatchMaterial> materials = const [], required this.createdAt,  List<StageState> stages = const []}): _materials = materials,_stages = stages;
  factory _Batch.fromJson(Map<String, dynamic> json) => _$BatchFromJson(json);

@override final  int id;
@override final  String code;
@override final  int filialId;
@override final  int? modelId;
@override final  String? modelName;
@override final  int? cutQty;
@override final  String status;
@override final  String? note;
@override final  String? photoUrl;
@override final  String? thumbUrl;
@override@JsonKey() final  String totalKg;
 final  List<BatchMaterial> _materials;
@override@JsonKey() List<BatchMaterial> get materials {
  if (_materials is EqualUnmodifiableListView) return _materials;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_materials);
}

@override final  String createdAt;
 final  List<StageState> _stages;
@override@JsonKey() List<StageState> get stages {
  if (_stages is EqualUnmodifiableListView) return _stages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stages);
}


/// Create a copy of Batch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BatchCopyWith<_Batch> get copyWith => __$BatchCopyWithImpl<_Batch>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BatchToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Batch&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.filialId, filialId) || other.filialId == filialId)&&(identical(other.modelId, modelId) || other.modelId == modelId)&&(identical(other.modelName, modelName) || other.modelName == modelName)&&(identical(other.cutQty, cutQty) || other.cutQty == cutQty)&&(identical(other.status, status) || other.status == status)&&(identical(other.note, note) || other.note == note)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.thumbUrl, thumbUrl) || other.thumbUrl == thumbUrl)&&(identical(other.totalKg, totalKg) || other.totalKg == totalKg)&&const DeepCollectionEquality().equals(other.materials, _materials)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&const DeepCollectionEquality().equals(other.stages, _stages));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,code,filialId,modelId,modelName,cutQty,status,note,photoUrl,thumbUrl,totalKg,const DeepCollectionEquality().hash(_materials),createdAt,const DeepCollectionEquality().hash(_stages));
}

@override
String toString() {
    return 'Batch(id: $id, code: $code, filialId: $filialId, modelId: $modelId, modelName: $modelName, cutQty: $cutQty, status: $status, note: $note, photoUrl: $photoUrl, thumbUrl: $thumbUrl, totalKg: $totalKg, materials: $materials, createdAt: $createdAt, stages: $stages)';
}


}

/// @nodoc
abstract mixin class _$BatchCopyWith<$Res> implements $BatchCopyWith<$Res> {
  factory _$BatchCopyWith(_Batch value, $Res Function(_Batch) _then) = __$BatchCopyWithImpl;
@override @useResult
$Res call({
 int id, String code, int filialId, int? modelId, String? modelName, int? cutQty, String status, String? note, String? photoUrl, String? thumbUrl, String totalKg, List<BatchMaterial> materials, String createdAt, List<StageState> stages
});




}
/// @nodoc
class __$BatchCopyWithImpl<$Res>
    implements _$BatchCopyWith<$Res> {
  __$BatchCopyWithImpl(this._self, this._then);

  final _Batch _self;
  final $Res Function(_Batch) _then;

/// Create a copy of Batch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? filialId = null,Object? modelId = freezed,Object? modelName = freezed,Object? cutQty = freezed,Object? status = null,Object? note = freezed,Object? photoUrl = freezed,Object? thumbUrl = freezed,Object? totalKg = null,Object? materials = null,Object? createdAt = null,Object? stages = null,}) {
  return _then(_Batch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,filialId: null == filialId ? _self.filialId : filialId // ignore: cast_nullable_to_non_nullable
as int,modelId: freezed == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as int?,modelName: freezed == modelName ? _self.modelName : modelName // ignore: cast_nullable_to_non_nullable
as String?,cutQty: freezed == cutQty ? _self.cutQty : cutQty // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,thumbUrl: freezed == thumbUrl ? _self.thumbUrl : thumbUrl // ignore: cast_nullable_to_non_nullable
as String?,totalKg: null == totalKg ? _self.totalKg : totalKg // ignore: cast_nullable_to_non_nullable
as String,materials: null == materials ? _self._materials : materials // ignore: cast_nullable_to_non_nullable
as List<BatchMaterial>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,stages: null == stages ? _self._stages : stages // ignore: cast_nullable_to_non_nullable
as List<StageState>,
  ));
}


}


/// @nodoc
mixin _$StageState {

 String get stage; String get name; int get done; int get brak; int? get waiting;
/// Create a copy of StageState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StageStateCopyWith<StageState> get copyWith => _$StageStateCopyWithImpl<StageState>(this as StageState, _$identity);

  /// Serializes this StageState to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StageState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StageState&&(identical(other.stage, _this.stage) || other.stage == _this.stage)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.done, _this.done) || other.done == _this.done)&&(identical(other.brak, _this.brak) || other.brak == _this.brak)&&(identical(other.waiting, _this.waiting) || other.waiting == _this.waiting));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StageState;
  return Object.hash(runtimeType,_this.stage,_this.name,_this.done,_this.brak,_this.waiting);
}

@override
String toString() {
  final _this = this as StageState;
  return 'StageState(stage: ${_this.stage}, name: ${_this.name}, done: ${_this.done}, brak: ${_this.brak}, waiting: ${_this.waiting})';
}


}

/// @nodoc
abstract mixin class $StageStateCopyWith<$Res>  {
  factory $StageStateCopyWith(StageState value, $Res Function(StageState) _then) = _$StageStateCopyWithImpl;
@useResult
$Res call({
 String stage, String name, int done, int brak, int? waiting
});




}
/// @nodoc
class _$StageStateCopyWithImpl<$Res>
    implements $StageStateCopyWith<$Res> {
  _$StageStateCopyWithImpl(this._self, this._then);

  final StageState _self;
  final $Res Function(StageState) _then;

/// Create a copy of StageState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stage = null,Object? name = null,Object? done = null,Object? brak = null,Object? waiting = freezed,}) {
  return _then(StageState(
stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,brak: null == brak ? _self.brak : brak // ignore: cast_nullable_to_non_nullable
as int,waiting: freezed == waiting ? _self.waiting : waiting // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [StageState].
extension StageStatePatterns on StageState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StageState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StageState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StageState value)  $default,){
final _that = this;
switch (_that) {
case _StageState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StageState value)?  $default,){
final _that = this;
switch (_that) {
case _StageState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String stage,  String name,  int done,  int brak,  int? waiting)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StageState() when $default != null:
return $default(_that.stage,_that.name,_that.done,_that.brak,_that.waiting);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String stage,  String name,  int done,  int brak,  int? waiting)  $default,) {final _that = this;
switch (_that) {
case _StageState():
return $default(_that.stage,_that.name,_that.done,_that.brak,_that.waiting);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String stage,  String name,  int done,  int brak,  int? waiting)?  $default,) {final _that = this;
switch (_that) {
case _StageState() when $default != null:
return $default(_that.stage,_that.name,_that.done,_that.brak,_that.waiting);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StageState extends StageState {
  const _StageState({required this.stage, required this.name, required this.done, required this.brak, this.waiting}): super._();
  factory _StageState.fromJson(Map<String, dynamic> json) => _$StageStateFromJson(json);

@override final  String stage;
@override final  String name;
@override final  int done;
@override final  int brak;
@override final  int? waiting;

/// Create a copy of StageState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StageStateCopyWith<_StageState> get copyWith => __$StageStateCopyWithImpl<_StageState>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StageStateToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StageState&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.name, name) || other.name == name)&&(identical(other.done, done) || other.done == done)&&(identical(other.brak, brak) || other.brak == brak)&&(identical(other.waiting, waiting) || other.waiting == waiting));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,stage,name,done,brak,waiting);
}

@override
String toString() {
    return 'StageState(stage: $stage, name: $name, done: $done, brak: $brak, waiting: $waiting)';
}


}

/// @nodoc
abstract mixin class _$StageStateCopyWith<$Res> implements $StageStateCopyWith<$Res> {
  factory _$StageStateCopyWith(_StageState value, $Res Function(_StageState) _then) = __$StageStateCopyWithImpl;
@override @useResult
$Res call({
 String stage, String name, int done, int brak, int? waiting
});




}
/// @nodoc
class __$StageStateCopyWithImpl<$Res>
    implements _$StageStateCopyWith<$Res> {
  __$StageStateCopyWithImpl(this._self, this._then);

  final _StageState _self;
  final $Res Function(_StageState) _then;

/// Create a copy of StageState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? stage = null,Object? name = null,Object? done = null,Object? brak = null,Object? waiting = freezed,}) {
  return _then(_StageState(
stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,brak: null == brak ? _self.brak : brak // ignore: cast_nullable_to_non_nullable
as int,waiting: freezed == waiting ? _self.waiting : waiting // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$StageWork {

 int get id; int get batchId; String get stage; int get workerId; String? get workerName; int get qty; int get rateUzs; int get amountUzs; String get date;
/// Create a copy of StageWork
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StageWorkCopyWith<StageWork> get copyWith => _$StageWorkCopyWithImpl<StageWork>(this as StageWork, _$identity);

  /// Serializes this StageWork to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StageWork;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StageWork&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.batchId, _this.batchId) || other.batchId == _this.batchId)&&(identical(other.stage, _this.stage) || other.stage == _this.stage)&&(identical(other.workerId, _this.workerId) || other.workerId == _this.workerId)&&(identical(other.workerName, _this.workerName) || other.workerName == _this.workerName)&&(identical(other.qty, _this.qty) || other.qty == _this.qty)&&(identical(other.rateUzs, _this.rateUzs) || other.rateUzs == _this.rateUzs)&&(identical(other.amountUzs, _this.amountUzs) || other.amountUzs == _this.amountUzs)&&(identical(other.date, _this.date) || other.date == _this.date));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StageWork;
  return Object.hash(runtimeType,_this.id,_this.batchId,_this.stage,_this.workerId,_this.workerName,_this.qty,_this.rateUzs,_this.amountUzs,_this.date);
}

@override
String toString() {
  final _this = this as StageWork;
  return 'StageWork(id: ${_this.id}, batchId: ${_this.batchId}, stage: ${_this.stage}, workerId: ${_this.workerId}, workerName: ${_this.workerName}, qty: ${_this.qty}, rateUzs: ${_this.rateUzs}, amountUzs: ${_this.amountUzs}, date: ${_this.date})';
}


}

/// @nodoc
abstract mixin class $StageWorkCopyWith<$Res>  {
  factory $StageWorkCopyWith(StageWork value, $Res Function(StageWork) _then) = _$StageWorkCopyWithImpl;
@useResult
$Res call({
 int id, int batchId, String stage, int workerId, String? workerName, int qty, int rateUzs, int amountUzs, String date
});




}
/// @nodoc
class _$StageWorkCopyWithImpl<$Res>
    implements $StageWorkCopyWith<$Res> {
  _$StageWorkCopyWithImpl(this._self, this._then);

  final StageWork _self;
  final $Res Function(StageWork) _then;

/// Create a copy of StageWork
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? batchId = null,Object? stage = null,Object? workerId = null,Object? workerName = freezed,Object? qty = null,Object? rateUzs = null,Object? amountUzs = null,Object? date = null,}) {
  return _then(StageWork(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,batchId: null == batchId ? _self.batchId : batchId // ignore: cast_nullable_to_non_nullable
as int,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as String,workerId: null == workerId ? _self.workerId : workerId // ignore: cast_nullable_to_non_nullable
as int,workerName: freezed == workerName ? _self.workerName : workerName // ignore: cast_nullable_to_non_nullable
as String?,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,rateUzs: null == rateUzs ? _self.rateUzs : rateUzs // ignore: cast_nullable_to_non_nullable
as int,amountUzs: null == amountUzs ? _self.amountUzs : amountUzs // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [StageWork].
extension StageWorkPatterns on StageWork {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StageWork value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StageWork() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StageWork value)  $default,){
final _that = this;
switch (_that) {
case _StageWork():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StageWork value)?  $default,){
final _that = this;
switch (_that) {
case _StageWork() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int batchId,  String stage,  int workerId,  String? workerName,  int qty,  int rateUzs,  int amountUzs,  String date)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StageWork() when $default != null:
return $default(_that.id,_that.batchId,_that.stage,_that.workerId,_that.workerName,_that.qty,_that.rateUzs,_that.amountUzs,_that.date);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int batchId,  String stage,  int workerId,  String? workerName,  int qty,  int rateUzs,  int amountUzs,  String date)  $default,) {final _that = this;
switch (_that) {
case _StageWork():
return $default(_that.id,_that.batchId,_that.stage,_that.workerId,_that.workerName,_that.qty,_that.rateUzs,_that.amountUzs,_that.date);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int batchId,  String stage,  int workerId,  String? workerName,  int qty,  int rateUzs,  int amountUzs,  String date)?  $default,) {final _that = this;
switch (_that) {
case _StageWork() when $default != null:
return $default(_that.id,_that.batchId,_that.stage,_that.workerId,_that.workerName,_that.qty,_that.rateUzs,_that.amountUzs,_that.date);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StageWork extends StageWork {
  const _StageWork({required this.id, required this.batchId, required this.stage, required this.workerId, this.workerName, required this.qty, required this.rateUzs, required this.amountUzs, required this.date}): super._();
  factory _StageWork.fromJson(Map<String, dynamic> json) => _$StageWorkFromJson(json);

@override final  int id;
@override final  int batchId;
@override final  String stage;
@override final  int workerId;
@override final  String? workerName;
@override final  int qty;
@override final  int rateUzs;
@override final  int amountUzs;
@override final  String date;

/// Create a copy of StageWork
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StageWorkCopyWith<_StageWork> get copyWith => __$StageWorkCopyWithImpl<_StageWork>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StageWorkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StageWork&&(identical(other.id, id) || other.id == id)&&(identical(other.batchId, batchId) || other.batchId == batchId)&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.workerId, workerId) || other.workerId == workerId)&&(identical(other.workerName, workerName) || other.workerName == workerName)&&(identical(other.qty, qty) || other.qty == qty)&&(identical(other.rateUzs, rateUzs) || other.rateUzs == rateUzs)&&(identical(other.amountUzs, amountUzs) || other.amountUzs == amountUzs)&&(identical(other.date, date) || other.date == date));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,batchId,stage,workerId,workerName,qty,rateUzs,amountUzs,date);
}

@override
String toString() {
    return 'StageWork(id: $id, batchId: $batchId, stage: $stage, workerId: $workerId, workerName: $workerName, qty: $qty, rateUzs: $rateUzs, amountUzs: $amountUzs, date: $date)';
}


}

/// @nodoc
abstract mixin class _$StageWorkCopyWith<$Res> implements $StageWorkCopyWith<$Res> {
  factory _$StageWorkCopyWith(_StageWork value, $Res Function(_StageWork) _then) = __$StageWorkCopyWithImpl;
@override @useResult
$Res call({
 int id, int batchId, String stage, int workerId, String? workerName, int qty, int rateUzs, int amountUzs, String date
});




}
/// @nodoc
class __$StageWorkCopyWithImpl<$Res>
    implements _$StageWorkCopyWith<$Res> {
  __$StageWorkCopyWithImpl(this._self, this._then);

  final _StageWork _self;
  final $Res Function(_StageWork) _then;

/// Create a copy of StageWork
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? batchId = null,Object? stage = null,Object? workerId = null,Object? workerName = freezed,Object? qty = null,Object? rateUzs = null,Object? amountUzs = null,Object? date = null,}) {
  return _then(_StageWork(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,batchId: null == batchId ? _self.batchId : batchId // ignore: cast_nullable_to_non_nullable
as int,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as String,workerId: null == workerId ? _self.workerId : workerId // ignore: cast_nullable_to_non_nullable
as int,workerName: freezed == workerName ? _self.workerName : workerName // ignore: cast_nullable_to_non_nullable
as String?,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,rateUzs: null == rateUzs ? _self.rateUzs : rateUzs // ignore: cast_nullable_to_non_nullable
as int,amountUzs: null == amountUzs ? _self.amountUzs : amountUzs // ignore: cast_nullable_to_non_nullable
as int,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Defect {

 int get id; int get batchId; String get stage; int get qty; String? get note; String get date;
/// Create a copy of Defect
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DefectCopyWith<Defect> get copyWith => _$DefectCopyWithImpl<Defect>(this as Defect, _$identity);

  /// Serializes this Defect to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Defect;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Defect&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.batchId, _this.batchId) || other.batchId == _this.batchId)&&(identical(other.stage, _this.stage) || other.stage == _this.stage)&&(identical(other.qty, _this.qty) || other.qty == _this.qty)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.date, _this.date) || other.date == _this.date));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Defect;
  return Object.hash(runtimeType,_this.id,_this.batchId,_this.stage,_this.qty,_this.note,_this.date);
}

@override
String toString() {
  final _this = this as Defect;
  return 'Defect(id: ${_this.id}, batchId: ${_this.batchId}, stage: ${_this.stage}, qty: ${_this.qty}, note: ${_this.note}, date: ${_this.date})';
}


}

/// @nodoc
abstract mixin class $DefectCopyWith<$Res>  {
  factory $DefectCopyWith(Defect value, $Res Function(Defect) _then) = _$DefectCopyWithImpl;
@useResult
$Res call({
 int id, int batchId, String stage, int qty, String? note, String date
});




}
/// @nodoc
class _$DefectCopyWithImpl<$Res>
    implements $DefectCopyWith<$Res> {
  _$DefectCopyWithImpl(this._self, this._then);

  final Defect _self;
  final $Res Function(Defect) _then;

/// Create a copy of Defect
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? batchId = null,Object? stage = null,Object? qty = null,Object? note = freezed,Object? date = null,}) {
  return _then(Defect(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,batchId: null == batchId ? _self.batchId : batchId // ignore: cast_nullable_to_non_nullable
as int,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as String,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Defect].
extension DefectPatterns on Defect {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Defect value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Defect() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Defect value)  $default,){
final _that = this;
switch (_that) {
case _Defect():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Defect value)?  $default,){
final _that = this;
switch (_that) {
case _Defect() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int batchId,  String stage,  int qty,  String? note,  String date)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Defect() when $default != null:
return $default(_that.id,_that.batchId,_that.stage,_that.qty,_that.note,_that.date);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int batchId,  String stage,  int qty,  String? note,  String date)  $default,) {final _that = this;
switch (_that) {
case _Defect():
return $default(_that.id,_that.batchId,_that.stage,_that.qty,_that.note,_that.date);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int batchId,  String stage,  int qty,  String? note,  String date)?  $default,) {final _that = this;
switch (_that) {
case _Defect() when $default != null:
return $default(_that.id,_that.batchId,_that.stage,_that.qty,_that.note,_that.date);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Defect extends Defect {
  const _Defect({required this.id, required this.batchId, required this.stage, required this.qty, this.note, required this.date}): super._();
  factory _Defect.fromJson(Map<String, dynamic> json) => _$DefectFromJson(json);

@override final  int id;
@override final  int batchId;
@override final  String stage;
@override final  int qty;
@override final  String? note;
@override final  String date;

/// Create a copy of Defect
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DefectCopyWith<_Defect> get copyWith => __$DefectCopyWithImpl<_Defect>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DefectToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Defect&&(identical(other.id, id) || other.id == id)&&(identical(other.batchId, batchId) || other.batchId == batchId)&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.qty, qty) || other.qty == qty)&&(identical(other.note, note) || other.note == note)&&(identical(other.date, date) || other.date == date));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,batchId,stage,qty,note,date);
}

@override
String toString() {
    return 'Defect(id: $id, batchId: $batchId, stage: $stage, qty: $qty, note: $note, date: $date)';
}


}

/// @nodoc
abstract mixin class _$DefectCopyWith<$Res> implements $DefectCopyWith<$Res> {
  factory _$DefectCopyWith(_Defect value, $Res Function(_Defect) _then) = __$DefectCopyWithImpl;
@override @useResult
$Res call({
 int id, int batchId, String stage, int qty, String? note, String date
});




}
/// @nodoc
class __$DefectCopyWithImpl<$Res>
    implements _$DefectCopyWith<$Res> {
  __$DefectCopyWithImpl(this._self, this._then);

  final _Defect _self;
  final $Res Function(_Defect) _then;

/// Create a copy of Defect
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? batchId = null,Object? stage = null,Object? qty = null,Object? note = freezed,Object? date = null,}) {
  return _then(_Defect(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,batchId: null == batchId ? _self.batchId : batchId // ignore: cast_nullable_to_non_nullable
as int,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as String,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$StageCost {

 String get stage; String get name; int get qty; int get amountUzs; int get unitUzs;
/// Create a copy of StageCost
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StageCostCopyWith<StageCost> get copyWith => _$StageCostCopyWithImpl<StageCost>(this as StageCost, _$identity);

  /// Serializes this StageCost to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StageCost;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StageCost&&(identical(other.stage, _this.stage) || other.stage == _this.stage)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.qty, _this.qty) || other.qty == _this.qty)&&(identical(other.amountUzs, _this.amountUzs) || other.amountUzs == _this.amountUzs)&&(identical(other.unitUzs, _this.unitUzs) || other.unitUzs == _this.unitUzs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StageCost;
  return Object.hash(runtimeType,_this.stage,_this.name,_this.qty,_this.amountUzs,_this.unitUzs);
}

@override
String toString() {
  final _this = this as StageCost;
  return 'StageCost(stage: ${_this.stage}, name: ${_this.name}, qty: ${_this.qty}, amountUzs: ${_this.amountUzs}, unitUzs: ${_this.unitUzs})';
}


}

/// @nodoc
abstract mixin class $StageCostCopyWith<$Res>  {
  factory $StageCostCopyWith(StageCost value, $Res Function(StageCost) _then) = _$StageCostCopyWithImpl;
@useResult
$Res call({
 String stage, String name, int qty, int amountUzs, int unitUzs
});




}
/// @nodoc
class _$StageCostCopyWithImpl<$Res>
    implements $StageCostCopyWith<$Res> {
  _$StageCostCopyWithImpl(this._self, this._then);

  final StageCost _self;
  final $Res Function(StageCost) _then;

/// Create a copy of StageCost
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stage = null,Object? name = null,Object? qty = null,Object? amountUzs = null,Object? unitUzs = null,}) {
  return _then(StageCost(
stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,amountUzs: null == amountUzs ? _self.amountUzs : amountUzs // ignore: cast_nullable_to_non_nullable
as int,unitUzs: null == unitUzs ? _self.unitUzs : unitUzs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [StageCost].
extension StageCostPatterns on StageCost {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StageCost value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StageCost() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StageCost value)  $default,){
final _that = this;
switch (_that) {
case _StageCost():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StageCost value)?  $default,){
final _that = this;
switch (_that) {
case _StageCost() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String stage,  String name,  int qty,  int amountUzs,  int unitUzs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StageCost() when $default != null:
return $default(_that.stage,_that.name,_that.qty,_that.amountUzs,_that.unitUzs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String stage,  String name,  int qty,  int amountUzs,  int unitUzs)  $default,) {final _that = this;
switch (_that) {
case _StageCost():
return $default(_that.stage,_that.name,_that.qty,_that.amountUzs,_that.unitUzs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String stage,  String name,  int qty,  int amountUzs,  int unitUzs)?  $default,) {final _that = this;
switch (_that) {
case _StageCost() when $default != null:
return $default(_that.stage,_that.name,_that.qty,_that.amountUzs,_that.unitUzs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StageCost implements StageCost {
  const _StageCost({required this.stage, required this.name, required this.qty, required this.amountUzs, required this.unitUzs});
  factory _StageCost.fromJson(Map<String, dynamic> json) => _$StageCostFromJson(json);

@override final  String stage;
@override final  String name;
@override final  int qty;
@override final  int amountUzs;
@override final  int unitUzs;

/// Create a copy of StageCost
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StageCostCopyWith<_StageCost> get copyWith => __$StageCostCopyWithImpl<_StageCost>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StageCostToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StageCost&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.name, name) || other.name == name)&&(identical(other.qty, qty) || other.qty == qty)&&(identical(other.amountUzs, amountUzs) || other.amountUzs == amountUzs)&&(identical(other.unitUzs, unitUzs) || other.unitUzs == unitUzs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,stage,name,qty,amountUzs,unitUzs);
}

@override
String toString() {
    return 'StageCost(stage: $stage, name: $name, qty: $qty, amountUzs: $amountUzs, unitUzs: $unitUzs)';
}


}

/// @nodoc
abstract mixin class _$StageCostCopyWith<$Res> implements $StageCostCopyWith<$Res> {
  factory _$StageCostCopyWith(_StageCost value, $Res Function(_StageCost) _then) = __$StageCostCopyWithImpl;
@override @useResult
$Res call({
 String stage, String name, int qty, int amountUzs, int unitUzs
});




}
/// @nodoc
class __$StageCostCopyWithImpl<$Res>
    implements _$StageCostCopyWith<$Res> {
  __$StageCostCopyWithImpl(this._self, this._then);

  final _StageCost _self;
  final $Res Function(_StageCost) _then;

/// Create a copy of StageCost
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? stage = null,Object? name = null,Object? qty = null,Object? amountUzs = null,Object? unitUzs = null,}) {
  return _then(_StageCost(
stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,amountUzs: null == amountUzs ? _self.amountUzs : amountUzs // ignore: cast_nullable_to_non_nullable
as int,unitUzs: null == unitUzs ? _self.unitUzs : unitUzs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$BatchCost {

 int get materialUzs; int get cutQty; int get materialUnitUzs; List<StageCost> get stages; int get wagesUnitUzs; int get productionUnitUzs; int get overheadUnitUzs; int get unitCostUzs; int get producedQty; int get soldQty; int get availableQty;
/// Create a copy of BatchCost
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BatchCostCopyWith<BatchCost> get copyWith => _$BatchCostCopyWithImpl<BatchCost>(this as BatchCost, _$identity);

  /// Serializes this BatchCost to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BatchCost;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BatchCost&&(identical(other.materialUzs, _this.materialUzs) || other.materialUzs == _this.materialUzs)&&(identical(other.cutQty, _this.cutQty) || other.cutQty == _this.cutQty)&&(identical(other.materialUnitUzs, _this.materialUnitUzs) || other.materialUnitUzs == _this.materialUnitUzs)&&const DeepCollectionEquality().equals(other.stages, _this.stages)&&(identical(other.wagesUnitUzs, _this.wagesUnitUzs) || other.wagesUnitUzs == _this.wagesUnitUzs)&&(identical(other.productionUnitUzs, _this.productionUnitUzs) || other.productionUnitUzs == _this.productionUnitUzs)&&(identical(other.overheadUnitUzs, _this.overheadUnitUzs) || other.overheadUnitUzs == _this.overheadUnitUzs)&&(identical(other.unitCostUzs, _this.unitCostUzs) || other.unitCostUzs == _this.unitCostUzs)&&(identical(other.producedQty, _this.producedQty) || other.producedQty == _this.producedQty)&&(identical(other.soldQty, _this.soldQty) || other.soldQty == _this.soldQty)&&(identical(other.availableQty, _this.availableQty) || other.availableQty == _this.availableQty));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BatchCost;
  return Object.hash(runtimeType,_this.materialUzs,_this.cutQty,_this.materialUnitUzs,const DeepCollectionEquality().hash(_this.stages),_this.wagesUnitUzs,_this.productionUnitUzs,_this.overheadUnitUzs,_this.unitCostUzs,_this.producedQty,_this.soldQty,_this.availableQty);
}

@override
String toString() {
  final _this = this as BatchCost;
  return 'BatchCost(materialUzs: ${_this.materialUzs}, cutQty: ${_this.cutQty}, materialUnitUzs: ${_this.materialUnitUzs}, stages: ${_this.stages}, wagesUnitUzs: ${_this.wagesUnitUzs}, productionUnitUzs: ${_this.productionUnitUzs}, overheadUnitUzs: ${_this.overheadUnitUzs}, unitCostUzs: ${_this.unitCostUzs}, producedQty: ${_this.producedQty}, soldQty: ${_this.soldQty}, availableQty: ${_this.availableQty})';
}


}

/// @nodoc
abstract mixin class $BatchCostCopyWith<$Res>  {
  factory $BatchCostCopyWith(BatchCost value, $Res Function(BatchCost) _then) = _$BatchCostCopyWithImpl;
@useResult
$Res call({
 int materialUzs, int cutQty, int materialUnitUzs, List<StageCost> stages, int wagesUnitUzs, int productionUnitUzs, int overheadUnitUzs, int unitCostUzs, int producedQty, int soldQty, int availableQty
});




}
/// @nodoc
class _$BatchCostCopyWithImpl<$Res>
    implements $BatchCostCopyWith<$Res> {
  _$BatchCostCopyWithImpl(this._self, this._then);

  final BatchCost _self;
  final $Res Function(BatchCost) _then;

/// Create a copy of BatchCost
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? materialUzs = null,Object? cutQty = null,Object? materialUnitUzs = null,Object? stages = null,Object? wagesUnitUzs = null,Object? productionUnitUzs = null,Object? overheadUnitUzs = null,Object? unitCostUzs = null,Object? producedQty = null,Object? soldQty = null,Object? availableQty = null,}) {
  return _then(BatchCost(
materialUzs: null == materialUzs ? _self.materialUzs : materialUzs // ignore: cast_nullable_to_non_nullable
as int,cutQty: null == cutQty ? _self.cutQty : cutQty // ignore: cast_nullable_to_non_nullable
as int,materialUnitUzs: null == materialUnitUzs ? _self.materialUnitUzs : materialUnitUzs // ignore: cast_nullable_to_non_nullable
as int,stages: null == stages ? _self.stages : stages // ignore: cast_nullable_to_non_nullable
as List<StageCost>,wagesUnitUzs: null == wagesUnitUzs ? _self.wagesUnitUzs : wagesUnitUzs // ignore: cast_nullable_to_non_nullable
as int,productionUnitUzs: null == productionUnitUzs ? _self.productionUnitUzs : productionUnitUzs // ignore: cast_nullable_to_non_nullable
as int,overheadUnitUzs: null == overheadUnitUzs ? _self.overheadUnitUzs : overheadUnitUzs // ignore: cast_nullable_to_non_nullable
as int,unitCostUzs: null == unitCostUzs ? _self.unitCostUzs : unitCostUzs // ignore: cast_nullable_to_non_nullable
as int,producedQty: null == producedQty ? _self.producedQty : producedQty // ignore: cast_nullable_to_non_nullable
as int,soldQty: null == soldQty ? _self.soldQty : soldQty // ignore: cast_nullable_to_non_nullable
as int,availableQty: null == availableQty ? _self.availableQty : availableQty // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [BatchCost].
extension BatchCostPatterns on BatchCost {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BatchCost value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BatchCost() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BatchCost value)  $default,){
final _that = this;
switch (_that) {
case _BatchCost():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BatchCost value)?  $default,){
final _that = this;
switch (_that) {
case _BatchCost() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int materialUzs,  int cutQty,  int materialUnitUzs,  List<StageCost> stages,  int wagesUnitUzs,  int productionUnitUzs,  int overheadUnitUzs,  int unitCostUzs,  int producedQty,  int soldQty,  int availableQty)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BatchCost() when $default != null:
return $default(_that.materialUzs,_that.cutQty,_that.materialUnitUzs,_that.stages,_that.wagesUnitUzs,_that.productionUnitUzs,_that.overheadUnitUzs,_that.unitCostUzs,_that.producedQty,_that.soldQty,_that.availableQty);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int materialUzs,  int cutQty,  int materialUnitUzs,  List<StageCost> stages,  int wagesUnitUzs,  int productionUnitUzs,  int overheadUnitUzs,  int unitCostUzs,  int producedQty,  int soldQty,  int availableQty)  $default,) {final _that = this;
switch (_that) {
case _BatchCost():
return $default(_that.materialUzs,_that.cutQty,_that.materialUnitUzs,_that.stages,_that.wagesUnitUzs,_that.productionUnitUzs,_that.overheadUnitUzs,_that.unitCostUzs,_that.producedQty,_that.soldQty,_that.availableQty);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int materialUzs,  int cutQty,  int materialUnitUzs,  List<StageCost> stages,  int wagesUnitUzs,  int productionUnitUzs,  int overheadUnitUzs,  int unitCostUzs,  int producedQty,  int soldQty,  int availableQty)?  $default,) {final _that = this;
switch (_that) {
case _BatchCost() when $default != null:
return $default(_that.materialUzs,_that.cutQty,_that.materialUnitUzs,_that.stages,_that.wagesUnitUzs,_that.productionUnitUzs,_that.overheadUnitUzs,_that.unitCostUzs,_that.producedQty,_that.soldQty,_that.availableQty);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BatchCost implements BatchCost {
  const _BatchCost({required this.materialUzs, required this.cutQty, required this.materialUnitUzs,  List<StageCost> stages = const [], required this.wagesUnitUzs, required this.productionUnitUzs, required this.overheadUnitUzs, required this.unitCostUzs, required this.producedQty, required this.soldQty, required this.availableQty}): _stages = stages;
  factory _BatchCost.fromJson(Map<String, dynamic> json) => _$BatchCostFromJson(json);

@override final  int materialUzs;
@override final  int cutQty;
@override final  int materialUnitUzs;
 final  List<StageCost> _stages;
@override@JsonKey() List<StageCost> get stages {
  if (_stages is EqualUnmodifiableListView) return _stages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stages);
}

@override final  int wagesUnitUzs;
@override final  int productionUnitUzs;
@override final  int overheadUnitUzs;
@override final  int unitCostUzs;
@override final  int producedQty;
@override final  int soldQty;
@override final  int availableQty;

/// Create a copy of BatchCost
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BatchCostCopyWith<_BatchCost> get copyWith => __$BatchCostCopyWithImpl<_BatchCost>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BatchCostToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BatchCost&&(identical(other.materialUzs, materialUzs) || other.materialUzs == materialUzs)&&(identical(other.cutQty, cutQty) || other.cutQty == cutQty)&&(identical(other.materialUnitUzs, materialUnitUzs) || other.materialUnitUzs == materialUnitUzs)&&const DeepCollectionEquality().equals(other.stages, _stages)&&(identical(other.wagesUnitUzs, wagesUnitUzs) || other.wagesUnitUzs == wagesUnitUzs)&&(identical(other.productionUnitUzs, productionUnitUzs) || other.productionUnitUzs == productionUnitUzs)&&(identical(other.overheadUnitUzs, overheadUnitUzs) || other.overheadUnitUzs == overheadUnitUzs)&&(identical(other.unitCostUzs, unitCostUzs) || other.unitCostUzs == unitCostUzs)&&(identical(other.producedQty, producedQty) || other.producedQty == producedQty)&&(identical(other.soldQty, soldQty) || other.soldQty == soldQty)&&(identical(other.availableQty, availableQty) || other.availableQty == availableQty));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,materialUzs,cutQty,materialUnitUzs,const DeepCollectionEquality().hash(_stages),wagesUnitUzs,productionUnitUzs,overheadUnitUzs,unitCostUzs,producedQty,soldQty,availableQty);
}

@override
String toString() {
    return 'BatchCost(materialUzs: $materialUzs, cutQty: $cutQty, materialUnitUzs: $materialUnitUzs, stages: $stages, wagesUnitUzs: $wagesUnitUzs, productionUnitUzs: $productionUnitUzs, overheadUnitUzs: $overheadUnitUzs, unitCostUzs: $unitCostUzs, producedQty: $producedQty, soldQty: $soldQty, availableQty: $availableQty)';
}


}

/// @nodoc
abstract mixin class _$BatchCostCopyWith<$Res> implements $BatchCostCopyWith<$Res> {
  factory _$BatchCostCopyWith(_BatchCost value, $Res Function(_BatchCost) _then) = __$BatchCostCopyWithImpl;
@override @useResult
$Res call({
 int materialUzs, int cutQty, int materialUnitUzs, List<StageCost> stages, int wagesUnitUzs, int productionUnitUzs, int overheadUnitUzs, int unitCostUzs, int producedQty, int soldQty, int availableQty
});




}
/// @nodoc
class __$BatchCostCopyWithImpl<$Res>
    implements _$BatchCostCopyWith<$Res> {
  __$BatchCostCopyWithImpl(this._self, this._then);

  final _BatchCost _self;
  final $Res Function(_BatchCost) _then;

/// Create a copy of BatchCost
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? materialUzs = null,Object? cutQty = null,Object? materialUnitUzs = null,Object? stages = null,Object? wagesUnitUzs = null,Object? productionUnitUzs = null,Object? overheadUnitUzs = null,Object? unitCostUzs = null,Object? producedQty = null,Object? soldQty = null,Object? availableQty = null,}) {
  return _then(_BatchCost(
materialUzs: null == materialUzs ? _self.materialUzs : materialUzs // ignore: cast_nullable_to_non_nullable
as int,cutQty: null == cutQty ? _self.cutQty : cutQty // ignore: cast_nullable_to_non_nullable
as int,materialUnitUzs: null == materialUnitUzs ? _self.materialUnitUzs : materialUnitUzs // ignore: cast_nullable_to_non_nullable
as int,stages: null == stages ? _self._stages : stages // ignore: cast_nullable_to_non_nullable
as List<StageCost>,wagesUnitUzs: null == wagesUnitUzs ? _self.wagesUnitUzs : wagesUnitUzs // ignore: cast_nullable_to_non_nullable
as int,productionUnitUzs: null == productionUnitUzs ? _self.productionUnitUzs : productionUnitUzs // ignore: cast_nullable_to_non_nullable
as int,overheadUnitUzs: null == overheadUnitUzs ? _self.overheadUnitUzs : overheadUnitUzs // ignore: cast_nullable_to_non_nullable
as int,unitCostUzs: null == unitCostUzs ? _self.unitCostUzs : unitCostUzs // ignore: cast_nullable_to_non_nullable
as int,producedQty: null == producedQty ? _self.producedQty : producedQty // ignore: cast_nullable_to_non_nullable
as int,soldQty: null == soldQty ? _self.soldQty : soldQty // ignore: cast_nullable_to_non_nullable
as int,availableQty: null == availableQty ? _self.availableQty : availableQty // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$BatchDetail {

 int get id; String get code; int get filialId; int? get modelId; String? get modelName; int? get cutQty; String get status; String? get note; String? get photoUrl; String? get thumbUrl; String get totalKg; List<BatchMaterial> get materials; String get createdAt; List<StageState> get stages; List<StageWork> get works; List<Defect> get defects; BatchCost? get cost;
/// Create a copy of BatchDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BatchDetailCopyWith<BatchDetail> get copyWith => _$BatchDetailCopyWithImpl<BatchDetail>(this as BatchDetail, _$identity);

  /// Serializes this BatchDetail to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BatchDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BatchDetail&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.filialId, _this.filialId) || other.filialId == _this.filialId)&&(identical(other.modelId, _this.modelId) || other.modelId == _this.modelId)&&(identical(other.modelName, _this.modelName) || other.modelName == _this.modelName)&&(identical(other.cutQty, _this.cutQty) || other.cutQty == _this.cutQty)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl)&&(identical(other.thumbUrl, _this.thumbUrl) || other.thumbUrl == _this.thumbUrl)&&(identical(other.totalKg, _this.totalKg) || other.totalKg == _this.totalKg)&&const DeepCollectionEquality().equals(other.materials, _this.materials)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&const DeepCollectionEquality().equals(other.stages, _this.stages)&&const DeepCollectionEquality().equals(other.works, _this.works)&&const DeepCollectionEquality().equals(other.defects, _this.defects)&&(identical(other.cost, _this.cost) || other.cost == _this.cost));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BatchDetail;
  return Object.hash(runtimeType,_this.id,_this.code,_this.filialId,_this.modelId,_this.modelName,_this.cutQty,_this.status,_this.note,_this.photoUrl,_this.thumbUrl,_this.totalKg,const DeepCollectionEquality().hash(_this.materials),_this.createdAt,const DeepCollectionEquality().hash(_this.stages),const DeepCollectionEquality().hash(_this.works),const DeepCollectionEquality().hash(_this.defects),_this.cost);
}

@override
String toString() {
  final _this = this as BatchDetail;
  return 'BatchDetail(id: ${_this.id}, code: ${_this.code}, filialId: ${_this.filialId}, modelId: ${_this.modelId}, modelName: ${_this.modelName}, cutQty: ${_this.cutQty}, status: ${_this.status}, note: ${_this.note}, photoUrl: ${_this.photoUrl}, thumbUrl: ${_this.thumbUrl}, totalKg: ${_this.totalKg}, materials: ${_this.materials}, createdAt: ${_this.createdAt}, stages: ${_this.stages}, works: ${_this.works}, defects: ${_this.defects}, cost: ${_this.cost})';
}


}

/// @nodoc
abstract mixin class $BatchDetailCopyWith<$Res>  {
  factory $BatchDetailCopyWith(BatchDetail value, $Res Function(BatchDetail) _then) = _$BatchDetailCopyWithImpl;
@useResult
$Res call({
 int id, String code, int filialId, int? modelId, String? modelName, int? cutQty, String status, String? note, String? photoUrl, String? thumbUrl, String totalKg, List<BatchMaterial> materials, String createdAt, List<StageState> stages, List<StageWork> works, List<Defect> defects, BatchCost? cost
});


$BatchCostCopyWith<$Res>? get cost;

}
/// @nodoc
class _$BatchDetailCopyWithImpl<$Res>
    implements $BatchDetailCopyWith<$Res> {
  _$BatchDetailCopyWithImpl(this._self, this._then);

  final BatchDetail _self;
  final $Res Function(BatchDetail) _then;

/// Create a copy of BatchDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? filialId = null,Object? modelId = freezed,Object? modelName = freezed,Object? cutQty = freezed,Object? status = null,Object? note = freezed,Object? photoUrl = freezed,Object? thumbUrl = freezed,Object? totalKg = null,Object? materials = null,Object? createdAt = null,Object? stages = null,Object? works = null,Object? defects = null,Object? cost = freezed,}) {
  return _then(BatchDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,filialId: null == filialId ? _self.filialId : filialId // ignore: cast_nullable_to_non_nullable
as int,modelId: freezed == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as int?,modelName: freezed == modelName ? _self.modelName : modelName // ignore: cast_nullable_to_non_nullable
as String?,cutQty: freezed == cutQty ? _self.cutQty : cutQty // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,thumbUrl: freezed == thumbUrl ? _self.thumbUrl : thumbUrl // ignore: cast_nullable_to_non_nullable
as String?,totalKg: null == totalKg ? _self.totalKg : totalKg // ignore: cast_nullable_to_non_nullable
as String,materials: null == materials ? _self.materials : materials // ignore: cast_nullable_to_non_nullable
as List<BatchMaterial>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,stages: null == stages ? _self.stages : stages // ignore: cast_nullable_to_non_nullable
as List<StageState>,works: null == works ? _self.works : works // ignore: cast_nullable_to_non_nullable
as List<StageWork>,defects: null == defects ? _self.defects : defects // ignore: cast_nullable_to_non_nullable
as List<Defect>,cost: freezed == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as BatchCost?,
  ));
}
/// Create a copy of BatchDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BatchCostCopyWith<$Res>? get cost {
    if (_self.cost == null) {
    return null;
  }

  return $BatchCostCopyWith<$Res>(_self.cost!, (value) {
    return _then(_self.copyWith(cost: value));
  });
}
}


/// Adds pattern-matching-related methods to [BatchDetail].
extension BatchDetailPatterns on BatchDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BatchDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BatchDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BatchDetail value)  $default,){
final _that = this;
switch (_that) {
case _BatchDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BatchDetail value)?  $default,){
final _that = this;
switch (_that) {
case _BatchDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String code,  int filialId,  int? modelId,  String? modelName,  int? cutQty,  String status,  String? note,  String? photoUrl,  String? thumbUrl,  String totalKg,  List<BatchMaterial> materials,  String createdAt,  List<StageState> stages,  List<StageWork> works,  List<Defect> defects,  BatchCost? cost)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BatchDetail() when $default != null:
return $default(_that.id,_that.code,_that.filialId,_that.modelId,_that.modelName,_that.cutQty,_that.status,_that.note,_that.photoUrl,_that.thumbUrl,_that.totalKg,_that.materials,_that.createdAt,_that.stages,_that.works,_that.defects,_that.cost);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String code,  int filialId,  int? modelId,  String? modelName,  int? cutQty,  String status,  String? note,  String? photoUrl,  String? thumbUrl,  String totalKg,  List<BatchMaterial> materials,  String createdAt,  List<StageState> stages,  List<StageWork> works,  List<Defect> defects,  BatchCost? cost)  $default,) {final _that = this;
switch (_that) {
case _BatchDetail():
return $default(_that.id,_that.code,_that.filialId,_that.modelId,_that.modelName,_that.cutQty,_that.status,_that.note,_that.photoUrl,_that.thumbUrl,_that.totalKg,_that.materials,_that.createdAt,_that.stages,_that.works,_that.defects,_that.cost);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String code,  int filialId,  int? modelId,  String? modelName,  int? cutQty,  String status,  String? note,  String? photoUrl,  String? thumbUrl,  String totalKg,  List<BatchMaterial> materials,  String createdAt,  List<StageState> stages,  List<StageWork> works,  List<Defect> defects,  BatchCost? cost)?  $default,) {final _that = this;
switch (_that) {
case _BatchDetail() when $default != null:
return $default(_that.id,_that.code,_that.filialId,_that.modelId,_that.modelName,_that.cutQty,_that.status,_that.note,_that.photoUrl,_that.thumbUrl,_that.totalKg,_that.materials,_that.createdAt,_that.stages,_that.works,_that.defects,_that.cost);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BatchDetail extends BatchDetail {
  const _BatchDetail({required this.id, required this.code, required this.filialId, this.modelId, this.modelName, this.cutQty, required this.status, this.note, this.photoUrl, this.thumbUrl, this.totalKg = '0.000',  List<BatchMaterial> materials = const [], required this.createdAt,  List<StageState> stages = const [],  List<StageWork> works = const [],  List<Defect> defects = const [], this.cost}): _materials = materials,_stages = stages,_works = works,_defects = defects,super._();
  factory _BatchDetail.fromJson(Map<String, dynamic> json) => _$BatchDetailFromJson(json);

@override final  int id;
@override final  String code;
@override final  int filialId;
@override final  int? modelId;
@override final  String? modelName;
@override final  int? cutQty;
@override final  String status;
@override final  String? note;
@override final  String? photoUrl;
@override final  String? thumbUrl;
@override@JsonKey() final  String totalKg;
 final  List<BatchMaterial> _materials;
@override@JsonKey() List<BatchMaterial> get materials {
  if (_materials is EqualUnmodifiableListView) return _materials;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_materials);
}

@override final  String createdAt;
 final  List<StageState> _stages;
@override@JsonKey() List<StageState> get stages {
  if (_stages is EqualUnmodifiableListView) return _stages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stages);
}

 final  List<StageWork> _works;
@override@JsonKey() List<StageWork> get works {
  if (_works is EqualUnmodifiableListView) return _works;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_works);
}

 final  List<Defect> _defects;
@override@JsonKey() List<Defect> get defects {
  if (_defects is EqualUnmodifiableListView) return _defects;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_defects);
}

@override final  BatchCost? cost;

/// Create a copy of BatchDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BatchDetailCopyWith<_BatchDetail> get copyWith => __$BatchDetailCopyWithImpl<_BatchDetail>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BatchDetailToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BatchDetail&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.filialId, filialId) || other.filialId == filialId)&&(identical(other.modelId, modelId) || other.modelId == modelId)&&(identical(other.modelName, modelName) || other.modelName == modelName)&&(identical(other.cutQty, cutQty) || other.cutQty == cutQty)&&(identical(other.status, status) || other.status == status)&&(identical(other.note, note) || other.note == note)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.thumbUrl, thumbUrl) || other.thumbUrl == thumbUrl)&&(identical(other.totalKg, totalKg) || other.totalKg == totalKg)&&const DeepCollectionEquality().equals(other.materials, _materials)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&const DeepCollectionEquality().equals(other.stages, _stages)&&const DeepCollectionEquality().equals(other.works, _works)&&const DeepCollectionEquality().equals(other.defects, _defects)&&(identical(other.cost, cost) || other.cost == cost));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,code,filialId,modelId,modelName,cutQty,status,note,photoUrl,thumbUrl,totalKg,const DeepCollectionEquality().hash(_materials),createdAt,const DeepCollectionEquality().hash(_stages),const DeepCollectionEquality().hash(_works),const DeepCollectionEquality().hash(_defects),cost);
}

@override
String toString() {
    return 'BatchDetail(id: $id, code: $code, filialId: $filialId, modelId: $modelId, modelName: $modelName, cutQty: $cutQty, status: $status, note: $note, photoUrl: $photoUrl, thumbUrl: $thumbUrl, totalKg: $totalKg, materials: $materials, createdAt: $createdAt, stages: $stages, works: $works, defects: $defects, cost: $cost)';
}


}

/// @nodoc
abstract mixin class _$BatchDetailCopyWith<$Res> implements $BatchDetailCopyWith<$Res> {
  factory _$BatchDetailCopyWith(_BatchDetail value, $Res Function(_BatchDetail) _then) = __$BatchDetailCopyWithImpl;
@override @useResult
$Res call({
 int id, String code, int filialId, int? modelId, String? modelName, int? cutQty, String status, String? note, String? photoUrl, String? thumbUrl, String totalKg, List<BatchMaterial> materials, String createdAt, List<StageState> stages, List<StageWork> works, List<Defect> defects, BatchCost? cost
});


@override $BatchCostCopyWith<$Res>? get cost;

}
/// @nodoc
class __$BatchDetailCopyWithImpl<$Res>
    implements _$BatchDetailCopyWith<$Res> {
  __$BatchDetailCopyWithImpl(this._self, this._then);

  final _BatchDetail _self;
  final $Res Function(_BatchDetail) _then;

/// Create a copy of BatchDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? filialId = null,Object? modelId = freezed,Object? modelName = freezed,Object? cutQty = freezed,Object? status = null,Object? note = freezed,Object? photoUrl = freezed,Object? thumbUrl = freezed,Object? totalKg = null,Object? materials = null,Object? createdAt = null,Object? stages = null,Object? works = null,Object? defects = null,Object? cost = freezed,}) {
  return _then(_BatchDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,filialId: null == filialId ? _self.filialId : filialId // ignore: cast_nullable_to_non_nullable
as int,modelId: freezed == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as int?,modelName: freezed == modelName ? _self.modelName : modelName // ignore: cast_nullable_to_non_nullable
as String?,cutQty: freezed == cutQty ? _self.cutQty : cutQty // ignore: cast_nullable_to_non_nullable
as int?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,thumbUrl: freezed == thumbUrl ? _self.thumbUrl : thumbUrl // ignore: cast_nullable_to_non_nullable
as String?,totalKg: null == totalKg ? _self.totalKg : totalKg // ignore: cast_nullable_to_non_nullable
as String,materials: null == materials ? _self._materials : materials // ignore: cast_nullable_to_non_nullable
as List<BatchMaterial>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,stages: null == stages ? _self._stages : stages // ignore: cast_nullable_to_non_nullable
as List<StageState>,works: null == works ? _self._works : works // ignore: cast_nullable_to_non_nullable
as List<StageWork>,defects: null == defects ? _self._defects : defects // ignore: cast_nullable_to_non_nullable
as List<Defect>,cost: freezed == cost ? _self.cost : cost // ignore: cast_nullable_to_non_nullable
as BatchCost?,
  ));
}

/// Create a copy of BatchDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BatchCostCopyWith<$Res>? get cost {
    if (_self.cost == null) {
    return null;
  }

  return $BatchCostCopyWith<$Res>(_self.cost!, (value) {
    return _then(_self.copyWith(cost: value));
  });
}
}

// dart format on
