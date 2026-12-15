// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'garment_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GarmentModel _$GarmentModelFromJson(Map<String, dynamic> json) =>
    _GarmentModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      color: json['color'] as String?,
      photoUrl: json['photo_url'] as String?,
      thumbUrl: json['thumb_url'] as String?,
      dtfPriceUzs: (json['dtf_price_uzs'] as num?)?.toInt(),
      isActive: json['is_active'] as bool,
      parts:
          (json['parts'] as List<dynamic>?)
              ?.map((e) => ModelPart.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      stages:
          (json['stages'] as List<dynamic>?)
              ?.map((e) => ModelStage.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$GarmentModelToJson(_GarmentModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'color': instance.color,
      'photo_url': instance.photoUrl,
      'thumb_url': instance.thumbUrl,
      'dtf_price_uzs': instance.dtfPriceUzs,
      'is_active': instance.isActive,
      'parts': instance.parts.map((e) => e.toJson()).toList(),
      'stages': instance.stages.map((e) => e.toJson()).toList(),
    };

_ModelPart _$ModelPartFromJson(Map<String, dynamic> json) => _ModelPart(
  id: (json['id'] as num?)?.toInt(),
  name: json['name'] as String,
  sort: (json['sort'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$ModelPartToJson(_ModelPart instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'sort': instance.sort,
    };

_ModelStage _$ModelStageFromJson(Map<String, dynamic> json) => _ModelStage(
  stage: json['stage'] as String,
  enabled: json['enabled'] as bool,
  priceUzs: (json['price_uzs'] as num?)?.toInt() ?? 0,
  extraUzs: (json['extra_uzs'] as num?)?.toInt() ?? 0,
  rateUzs: (json['rate_uzs'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$ModelStageToJson(_ModelStage instance) =>
    <String, dynamic>{
      'stage': instance.stage,
      'enabled': instance.enabled,
      'price_uzs': instance.priceUzs,
      'extra_uzs': instance.extraUzs,
      'rate_uzs': instance.rateUzs,
    };
