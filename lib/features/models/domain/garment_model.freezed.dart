// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'garment_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GarmentModel {

 int get id; String get name; String? get color; String? get photoUrl; String? get thumbUrl; int? get dtfPriceUzs; bool get isActive; List<ModelPart> get parts; List<ModelStage> get stages;
/// Create a copy of GarmentModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GarmentModelCopyWith<GarmentModel> get copyWith => _$GarmentModelCopyWithImpl<GarmentModel>(this as GarmentModel, _$identity);

  /// Serializes this GarmentModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GarmentModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GarmentModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl)&&(identical(other.thumbUrl, _this.thumbUrl) || other.thumbUrl == _this.thumbUrl)&&(identical(other.dtfPriceUzs, _this.dtfPriceUzs) || other.dtfPriceUzs == _this.dtfPriceUzs)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&const DeepCollectionEquality().equals(other.parts, _this.parts)&&const DeepCollectionEquality().equals(other.stages, _this.stages));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GarmentModel;
  return Object.hash(runtimeType,_this.id,_this.name,_this.color,_this.photoUrl,_this.thumbUrl,_this.dtfPriceUzs,_this.isActive,const DeepCollectionEquality().hash(_this.parts),const DeepCollectionEquality().hash(_this.stages));
}

@override
String toString() {
  final _this = this as GarmentModel;
  return 'GarmentModel(id: ${_this.id}, name: ${_this.name}, color: ${_this.color}, photoUrl: ${_this.photoUrl}, thumbUrl: ${_this.thumbUrl}, dtfPriceUzs: ${_this.dtfPriceUzs}, isActive: ${_this.isActive}, parts: ${_this.parts}, stages: ${_this.stages})';
}


}

/// @nodoc
abstract mixin class $GarmentModelCopyWith<$Res>  {
  factory $GarmentModelCopyWith(GarmentModel value, $Res Function(GarmentModel) _then) = _$GarmentModelCopyWithImpl;
@useResult
$Res call({
 int id, String name, String? color, String? photoUrl, String? thumbUrl, int? dtfPriceUzs, bool isActive, List<ModelPart> parts, List<ModelStage> stages
});




}
/// @nodoc
class _$GarmentModelCopyWithImpl<$Res>
    implements $GarmentModelCopyWith<$Res> {
  _$GarmentModelCopyWithImpl(this._self, this._then);

  final GarmentModel _self;
  final $Res Function(GarmentModel) _then;

/// Create a copy of GarmentModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? color = freezed,Object? photoUrl = freezed,Object? thumbUrl = freezed,Object? dtfPriceUzs = freezed,Object? isActive = null,Object? parts = null,Object? stages = null,}) {
  return _then(GarmentModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,thumbUrl: freezed == thumbUrl ? _self.thumbUrl : thumbUrl // ignore: cast_nullable_to_non_nullable
as String?,dtfPriceUzs: freezed == dtfPriceUzs ? _self.dtfPriceUzs : dtfPriceUzs // ignore: cast_nullable_to_non_nullable
as int?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,parts: null == parts ? _self.parts : parts // ignore: cast_nullable_to_non_nullable
as List<ModelPart>,stages: null == stages ? _self.stages : stages // ignore: cast_nullable_to_non_nullable
as List<ModelStage>,
  ));
}

}


/// Adds pattern-matching-related methods to [GarmentModel].
extension GarmentModelPatterns on GarmentModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GarmentModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GarmentModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GarmentModel value)  $default,){
final _that = this;
switch (_that) {
case _GarmentModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GarmentModel value)?  $default,){
final _that = this;
switch (_that) {
case _GarmentModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String? color,  String? photoUrl,  String? thumbUrl,  int? dtfPriceUzs,  bool isActive,  List<ModelPart> parts,  List<ModelStage> stages)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GarmentModel() when $default != null:
return $default(_that.id,_that.name,_that.color,_that.photoUrl,_that.thumbUrl,_that.dtfPriceUzs,_that.isActive,_that.parts,_that.stages);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String? color,  String? photoUrl,  String? thumbUrl,  int? dtfPriceUzs,  bool isActive,  List<ModelPart> parts,  List<ModelStage> stages)  $default,) {final _that = this;
switch (_that) {
case _GarmentModel():
return $default(_that.id,_that.name,_that.color,_that.photoUrl,_that.thumbUrl,_that.dtfPriceUzs,_that.isActive,_that.parts,_that.stages);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String? color,  String? photoUrl,  String? thumbUrl,  int? dtfPriceUzs,  bool isActive,  List<ModelPart> parts,  List<ModelStage> stages)?  $default,) {final _that = this;
switch (_that) {
case _GarmentModel() when $default != null:
return $default(_that.id,_that.name,_that.color,_that.photoUrl,_that.thumbUrl,_that.dtfPriceUzs,_that.isActive,_that.parts,_that.stages);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GarmentModel extends GarmentModel {
  const _GarmentModel({required this.id, required this.name, this.color, this.photoUrl, this.thumbUrl, this.dtfPriceUzs, required this.isActive,  List<ModelPart> parts = const [],  List<ModelStage> stages = const []}): _parts = parts,_stages = stages,super._();
  factory _GarmentModel.fromJson(Map<String, dynamic> json) => _$GarmentModelFromJson(json);

@override final  int id;
@override final  String name;
@override final  String? color;
@override final  String? photoUrl;
@override final  String? thumbUrl;
@override final  int? dtfPriceUzs;
@override final  bool isActive;
 final  List<ModelPart> _parts;
@override@JsonKey() List<ModelPart> get parts {
  if (_parts is EqualUnmodifiableListView) return _parts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_parts);
}

 final  List<ModelStage> _stages;
@override@JsonKey() List<ModelStage> get stages {
  if (_stages is EqualUnmodifiableListView) return _stages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stages);
}


/// Create a copy of GarmentModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GarmentModelCopyWith<_GarmentModel> get copyWith => __$GarmentModelCopyWithImpl<_GarmentModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GarmentModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GarmentModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.color, color) || other.color == color)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.thumbUrl, thumbUrl) || other.thumbUrl == thumbUrl)&&(identical(other.dtfPriceUzs, dtfPriceUzs) || other.dtfPriceUzs == dtfPriceUzs)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&const DeepCollectionEquality().equals(other.parts, _parts)&&const DeepCollectionEquality().equals(other.stages, _stages));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,color,photoUrl,thumbUrl,dtfPriceUzs,isActive,const DeepCollectionEquality().hash(_parts),const DeepCollectionEquality().hash(_stages));
}

@override
String toString() {
    return 'GarmentModel(id: $id, name: $name, color: $color, photoUrl: $photoUrl, thumbUrl: $thumbUrl, dtfPriceUzs: $dtfPriceUzs, isActive: $isActive, parts: $parts, stages: $stages)';
}


}

/// @nodoc
abstract mixin class _$GarmentModelCopyWith<$Res> implements $GarmentModelCopyWith<$Res> {
  factory _$GarmentModelCopyWith(_GarmentModel value, $Res Function(_GarmentModel) _then) = __$GarmentModelCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String? color, String? photoUrl, String? thumbUrl, int? dtfPriceUzs, bool isActive, List<ModelPart> parts, List<ModelStage> stages
});




}
/// @nodoc
class __$GarmentModelCopyWithImpl<$Res>
    implements _$GarmentModelCopyWith<$Res> {
  __$GarmentModelCopyWithImpl(this._self, this._then);

  final _GarmentModel _self;
  final $Res Function(_GarmentModel) _then;

/// Create a copy of GarmentModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? color = freezed,Object? photoUrl = freezed,Object? thumbUrl = freezed,Object? dtfPriceUzs = freezed,Object? isActive = null,Object? parts = null,Object? stages = null,}) {
  return _then(_GarmentModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,thumbUrl: freezed == thumbUrl ? _self.thumbUrl : thumbUrl // ignore: cast_nullable_to_non_nullable
as String?,dtfPriceUzs: freezed == dtfPriceUzs ? _self.dtfPriceUzs : dtfPriceUzs // ignore: cast_nullable_to_non_nullable
as int?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,parts: null == parts ? _self._parts : parts // ignore: cast_nullable_to_non_nullable
as List<ModelPart>,stages: null == stages ? _self._stages : stages // ignore: cast_nullable_to_non_nullable
as List<ModelStage>,
  ));
}


}


/// @nodoc
mixin _$ModelPart {

 int? get id; String get name; int get sort;
/// Create a copy of ModelPart
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModelPartCopyWith<ModelPart> get copyWith => _$ModelPartCopyWithImpl<ModelPart>(this as ModelPart, _$identity);

  /// Serializes this ModelPart to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ModelPart;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModelPart&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.sort, _this.sort) || other.sort == _this.sort));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ModelPart;
  return Object.hash(runtimeType,_this.id,_this.name,_this.sort);
}

@override
String toString() {
  final _this = this as ModelPart;
  return 'ModelPart(id: ${_this.id}, name: ${_this.name}, sort: ${_this.sort})';
}


}

/// @nodoc
abstract mixin class $ModelPartCopyWith<$Res>  {
  factory $ModelPartCopyWith(ModelPart value, $Res Function(ModelPart) _then) = _$ModelPartCopyWithImpl;
@useResult
$Res call({
 int? id, String name, int sort
});




}
/// @nodoc
class _$ModelPartCopyWithImpl<$Res>
    implements $ModelPartCopyWith<$Res> {
  _$ModelPartCopyWithImpl(this._self, this._then);

  final ModelPart _self;
  final $Res Function(ModelPart) _then;

/// Create a copy of ModelPart
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = null,Object? sort = null,}) {
  return _then(ModelPart(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ModelPart].
extension ModelPartPatterns on ModelPart {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ModelPart value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ModelPart() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ModelPart value)  $default,){
final _that = this;
switch (_that) {
case _ModelPart():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ModelPart value)?  $default,){
final _that = this;
switch (_that) {
case _ModelPart() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String name,  int sort)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ModelPart() when $default != null:
return $default(_that.id,_that.name,_that.sort);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String name,  int sort)  $default,) {final _that = this;
switch (_that) {
case _ModelPart():
return $default(_that.id,_that.name,_that.sort);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String name,  int sort)?  $default,) {final _that = this;
switch (_that) {
case _ModelPart() when $default != null:
return $default(_that.id,_that.name,_that.sort);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ModelPart implements ModelPart {
  const _ModelPart({this.id, required this.name, this.sort = 0});
  factory _ModelPart.fromJson(Map<String, dynamic> json) => _$ModelPartFromJson(json);

@override final  int? id;
@override final  String name;
@override@JsonKey() final  int sort;

/// Create a copy of ModelPart
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModelPartCopyWith<_ModelPart> get copyWith => __$ModelPartCopyWithImpl<_ModelPart>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ModelPartToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ModelPart&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.sort, sort) || other.sort == sort));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,sort);
}

@override
String toString() {
    return 'ModelPart(id: $id, name: $name, sort: $sort)';
}


}

/// @nodoc
abstract mixin class _$ModelPartCopyWith<$Res> implements $ModelPartCopyWith<$Res> {
  factory _$ModelPartCopyWith(_ModelPart value, $Res Function(_ModelPart) _then) = __$ModelPartCopyWithImpl;
@override @useResult
$Res call({
 int? id, String name, int sort
});




}
/// @nodoc
class __$ModelPartCopyWithImpl<$Res>
    implements _$ModelPartCopyWith<$Res> {
  __$ModelPartCopyWithImpl(this._self, this._then);

  final _ModelPart _self;
  final $Res Function(_ModelPart) _then;

/// Create a copy of ModelPart
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = null,Object? sort = null,}) {
  return _then(_ModelPart(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ModelStage {

 String get stage; bool get enabled; int get priceUzs; int get extraUzs; int get rateUzs;
/// Create a copy of ModelStage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModelStageCopyWith<ModelStage> get copyWith => _$ModelStageCopyWithImpl<ModelStage>(this as ModelStage, _$identity);

  /// Serializes this ModelStage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ModelStage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModelStage&&(identical(other.stage, _this.stage) || other.stage == _this.stage)&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.priceUzs, _this.priceUzs) || other.priceUzs == _this.priceUzs)&&(identical(other.extraUzs, _this.extraUzs) || other.extraUzs == _this.extraUzs)&&(identical(other.rateUzs, _this.rateUzs) || other.rateUzs == _this.rateUzs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ModelStage;
  return Object.hash(runtimeType,_this.stage,_this.enabled,_this.priceUzs,_this.extraUzs,_this.rateUzs);
}

@override
String toString() {
  final _this = this as ModelStage;
  return 'ModelStage(stage: ${_this.stage}, enabled: ${_this.enabled}, priceUzs: ${_this.priceUzs}, extraUzs: ${_this.extraUzs}, rateUzs: ${_this.rateUzs})';
}


}

/// @nodoc
abstract mixin class $ModelStageCopyWith<$Res>  {
  factory $ModelStageCopyWith(ModelStage value, $Res Function(ModelStage) _then) = _$ModelStageCopyWithImpl;
@useResult
$Res call({
 String stage, bool enabled, int priceUzs, int extraUzs, int rateUzs
});




}
/// @nodoc
class _$ModelStageCopyWithImpl<$Res>
    implements $ModelStageCopyWith<$Res> {
  _$ModelStageCopyWithImpl(this._self, this._then);

  final ModelStage _self;
  final $Res Function(ModelStage) _then;

/// Create a copy of ModelStage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stage = null,Object? enabled = null,Object? priceUzs = null,Object? extraUzs = null,Object? rateUzs = null,}) {
  return _then(ModelStage(
stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,priceUzs: null == priceUzs ? _self.priceUzs : priceUzs // ignore: cast_nullable_to_non_nullable
as int,extraUzs: null == extraUzs ? _self.extraUzs : extraUzs // ignore: cast_nullable_to_non_nullable
as int,rateUzs: null == rateUzs ? _self.rateUzs : rateUzs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ModelStage].
extension ModelStagePatterns on ModelStage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ModelStage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ModelStage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ModelStage value)  $default,){
final _that = this;
switch (_that) {
case _ModelStage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ModelStage value)?  $default,){
final _that = this;
switch (_that) {
case _ModelStage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String stage,  bool enabled,  int priceUzs,  int extraUzs,  int rateUzs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ModelStage() when $default != null:
return $default(_that.stage,_that.enabled,_that.priceUzs,_that.extraUzs,_that.rateUzs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String stage,  bool enabled,  int priceUzs,  int extraUzs,  int rateUzs)  $default,) {final _that = this;
switch (_that) {
case _ModelStage():
return $default(_that.stage,_that.enabled,_that.priceUzs,_that.extraUzs,_that.rateUzs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String stage,  bool enabled,  int priceUzs,  int extraUzs,  int rateUzs)?  $default,) {final _that = this;
switch (_that) {
case _ModelStage() when $default != null:
return $default(_that.stage,_that.enabled,_that.priceUzs,_that.extraUzs,_that.rateUzs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ModelStage implements ModelStage {
  const _ModelStage({required this.stage, required this.enabled, this.priceUzs = 0, this.extraUzs = 0, this.rateUzs = 0});
  factory _ModelStage.fromJson(Map<String, dynamic> json) => _$ModelStageFromJson(json);

@override final  String stage;
@override final  bool enabled;
@override@JsonKey() final  int priceUzs;
@override@JsonKey() final  int extraUzs;
@override@JsonKey() final  int rateUzs;

/// Create a copy of ModelStage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModelStageCopyWith<_ModelStage> get copyWith => __$ModelStageCopyWithImpl<_ModelStage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ModelStageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ModelStage&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.priceUzs, priceUzs) || other.priceUzs == priceUzs)&&(identical(other.extraUzs, extraUzs) || other.extraUzs == extraUzs)&&(identical(other.rateUzs, rateUzs) || other.rateUzs == rateUzs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,stage,enabled,priceUzs,extraUzs,rateUzs);
}

@override
String toString() {
    return 'ModelStage(stage: $stage, enabled: $enabled, priceUzs: $priceUzs, extraUzs: $extraUzs, rateUzs: $rateUzs)';
}


}

/// @nodoc
abstract mixin class _$ModelStageCopyWith<$Res> implements $ModelStageCopyWith<$Res> {
  factory _$ModelStageCopyWith(_ModelStage value, $Res Function(_ModelStage) _then) = __$ModelStageCopyWithImpl;
@override @useResult
$Res call({
 String stage, bool enabled, int priceUzs, int extraUzs, int rateUzs
});




}
/// @nodoc
class __$ModelStageCopyWithImpl<$Res>
    implements _$ModelStageCopyWith<$Res> {
  __$ModelStageCopyWithImpl(this._self, this._then);

  final _ModelStage _self;
  final $Res Function(_ModelStage) _then;

/// Create a copy of ModelStage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? stage = null,Object? enabled = null,Object? priceUzs = null,Object? extraUzs = null,Object? rateUzs = null,}) {
  return _then(_ModelStage(
stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,priceUzs: null == priceUzs ? _self.priceUzs : priceUzs // ignore: cast_nullable_to_non_nullable
as int,extraUzs: null == extraUzs ? _self.extraUzs : extraUzs // ignore: cast_nullable_to_non_nullable
as int,rateUzs: null == rateUzs ? _self.rateUzs : rateUzs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
