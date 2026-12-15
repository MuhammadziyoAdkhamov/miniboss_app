// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worker.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Worker _$WorkerFromJson(Map<String, dynamic> json) => _Worker(
  id: (json['id'] as num).toInt(),
  filialId: (json['filial_id'] as num).toInt(),
  fullName: json['full_name'] as String,
  phone: json['phone'] as String?,
  position: json['position'] as String,
  isActive: json['is_active'] as bool,
  hiredAt: json['hired_at'] as String?,
  firedAt: json['fired_at'] as String?,
);

Map<String, dynamic> _$WorkerToJson(_Worker instance) => <String, dynamic>{
  'id': instance.id,
  'filial_id': instance.filialId,
  'full_name': instance.fullName,
  'phone': instance.phone,
  'position': instance.position,
  'is_active': instance.isActive,
  'hired_at': instance.hiredAt,
  'fired_at': instance.firedAt,
};
