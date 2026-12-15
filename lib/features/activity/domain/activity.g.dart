// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ActivityEntry _$ActivityEntryFromJson(Map<String, dynamic> json) =>
    _ActivityEntry(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num?)?.toInt(),
      userName: json['user_name'] as String?,
      role: json['role'] as String?,
      filialId: (json['filial_id'] as num?)?.toInt(),
      action: json['action'] as String,
      entity: json['entity'] as String,
      entityId: (json['entity_id'] as num?)?.toInt(),
      text: json['text'] as String,
      before: json['before'] as Map<String, dynamic>?,
      after: json['after'] as Map<String, dynamic>?,
      at: json['at'] as String,
    );

Map<String, dynamic> _$ActivityEntryToJson(_ActivityEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'user_name': instance.userName,
      'role': instance.role,
      'filial_id': instance.filialId,
      'action': instance.action,
      'entity': instance.entity,
      'entity_id': instance.entityId,
      'text': instance.text,
      'before': instance.before,
      'after': instance.after,
      'at': instance.at,
    };
